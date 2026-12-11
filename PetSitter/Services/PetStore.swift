import Foundation
import SwiftUI
import UIKit

// MARK: - Storage locations

enum StorageLocation {
    static var root: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let url = base.appendingPathComponent("PetSitter", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static var photos: URL {
        let url = root.appendingPathComponent("Photos", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// Temporary exports (PDFs, cards, backups). Cleaned at every launch.
    static var exports: URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Exports", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func cleanExports() {
        try? FileManager.default.removeItem(at: FileManager.default.temporaryDirectory.appendingPathComponent("Exports"))
    }
}

// MARK: - Photos

enum PhotoStore {
    /// Decoded images, evicted automatically under memory pressure.
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 60
        return cache
    }()

    /// Saves a downscaled JPEG and returns its file name.
    static func save(_ image: UIImage, maxDimension: CGFloat = 1600) -> String? {
        let resized = image.resized(maxDimension: maxDimension)
        guard let data = resized.jpegData(compressionQuality: 0.85) else { return nil }
        let name = "\(UUID().uuidString).jpg"
        do {
            try data.write(to: StorageLocation.photos.appendingPathComponent(name), options: .atomic)
            cache.setObject(resized, forKey: name as NSString)
            return name
        } catch {
            return nil
        }
    }

    static func write(data: Data, named name: String) {
        try? data.write(to: StorageLocation.photos.appendingPathComponent(name), options: .atomic)
        cache.removeObject(forKey: name as NSString)
    }

    static func data(named name: String) -> Data? {
        try? Data(contentsOf: StorageLocation.photos.appendingPathComponent(name))
    }

    static func image(named name: String?) -> UIImage? {
        guard let name else { return nil }
        if let cached = cache.object(forKey: name as NSString) { return cached }
        guard let image = UIImage(contentsOfFile: StorageLocation.photos.appendingPathComponent(name).path) else { return nil }
        cache.setObject(image, forKey: name as NSString)
        return image
    }

    static func delete(_ name: String?) {
        guard let name else { return }
        cache.removeObject(forKey: name as NSString)
        try? FileManager.default.removeItem(at: StorageLocation.photos.appendingPathComponent(name))
    }

    static func deleteAll() {
        cache.removeAllObjects()
        try? FileManager.default.removeItem(at: StorageLocation.photos)
    }
}

extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage {
        let largest = max(size.width, size.height)
        guard largest > maxDimension else { return normalizedOrientation() }
        let scale = maxDimension / largest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    func normalizedOrientation() -> UIImage {
        guard imageOrientation != .up else { return self }
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = scale
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

// MARK: - Store

/// Local-first store. Everything lives in JSON files inside the app sandbox: no server, no account.
@Observable
final class PetStore {
    var pets: [Pet] = []
    var sessions: [SittingSession] = []
    var settings = AppSettings() {
        didSet { persist(settings, to: "settings.json") }
    }
    /// Completed timeline entries per day ("yyyy-MM-dd" -> entry ids).
    var completions: [String: Set<String>] = [:]

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    init() {
        load()
    }

    // MARK: Loading & saving

    private func load() {
        pets = read([Pet].self, from: "pets.json") ?? []
        sessions = read([SittingSession].self, from: "sessions.json") ?? []
        settings = read(AppSettings.self, from: "settings.json") ?? AppSettings()
        completions = read([String: Set<String>].self, from: "completions.json") ?? [:]
    }

    private func read<T: Decodable>(_ type: T.Type, from file: String) -> T? {
        let url = StorageLocation.root.appendingPathComponent(file)
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try decoder.decode(type, from: data)
        } catch {
            // Never silently lose data: move the unreadable file aside so the next save
            // cannot overwrite it. It can be recovered from the app container.
            let recovery = StorageLocation.root.appendingPathComponent("Recovery", isDirectory: true)
            try? FileManager.default.createDirectory(at: recovery, withIntermediateDirectories: true)
            let stamp = Int(Date().timeIntervalSince1970)
            try? FileManager.default.moveItem(at: url, to: recovery.appendingPathComponent("\(stamp)-\(file)"))
            return nil
        }
    }

    private func persist<T: Encodable>(_ value: T, to file: String) {
        let url = StorageLocation.root.appendingPathComponent(file)
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    private func savePets() { persist(pets, to: "pets.json") }
    private func saveSessions() { persist(sessions, to: "sessions.json") }
    private func saveCompletions() { persist(completions, to: "completions.json") }

    // MARK: Pets

    func pet(id: UUID) -> Pet? { pets.first { $0.id == id } }

    func upsert(_ pet: Pet) {
        var pet = pet
        pet.updatedAt = .now
        if let index = pets.firstIndex(where: { $0.id == pet.id }) {
            let old = pets[index]
            let removed = Set(old.allPhotoFileNames).subtracting(pet.allPhotoFileNames)
            removed.forEach { PhotoStore.delete($0) }
            pets[index] = pet
        } else {
            pets.append(pet)
        }
        savePets()
    }

    func delete(_ pet: Pet) {
        pet.allPhotoFileNames.forEach { PhotoStore.delete($0) }
        pets.removeAll { $0.id == pet.id }
        for index in sessions.indices {
            sessions[index].petIDs.removeAll { $0 == pet.id }
        }
        savePets()
        saveSessions()
    }

    func movePets(from source: IndexSet, to destination: Int) {
        pets.move(fromOffsets: source, toOffset: destination)
        savePets()
    }

    // MARK: Sessions

    func upsert(_ session: SittingSession) {
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index] = session
        } else {
            sessions.append(session)
        }
        sessions.sort { $0.start > $1.start }
        saveSessions()
    }

    func delete(_ session: SittingSession) {
        sessions.removeAll { $0.id == session.id }
        saveSessions()
    }

    // MARK: Daily checklist

    static func dayKey(_ date: Date = .now) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    func isDone(_ entry: TimelineEntry, on date: Date = .now) -> Bool {
        completions[Self.dayKey(date)]?.contains(entry.id) ?? false
    }

    func toggle(_ entry: TimelineEntry, on date: Date = .now) {
        let key = Self.dayKey(date)
        var set = completions[key] ?? []
        if set.contains(entry.id) { set.remove(entry.id) } else { set.insert(entry.id) }
        completions[key] = set
        // Keep only the last two weeks of history.
        if completions.count > 14 {
            let keep = completions.keys.sorted().suffix(14)
            completions = completions.filter { keep.contains($0.key) }
        }
        saveCompletions()
    }

    // MARK: Contacts

    /// The pet's contacts, with the owner's profile added when the pet has no owner contact.
    func contacts(for pet: Pet) -> [EmergencyContact] {
        var list = pet.contacts
        if !list.contains(where: { $0.role == .owner }), !settings.ownerName.isEmpty || !settings.ownerPhone.isEmpty {
            list.insert(EmergencyContact(role: .owner, name: settings.ownerName, phone: settings.ownerPhone, email: settings.ownerEmail), at: 0)
        }
        return list
    }

    // MARK: Backup

    func makeBackup() throws -> URL {
        var photos: [String: Data] = [:]
        for pet in pets {
            for name in pet.allPhotoFileNames {
                if let data = PhotoStore.data(named: name) { photos[name] = data }
            }
        }
        let backup = BackupFile(pets: pets, sessions: sessions, settings: settings, photos: photos)
        let data = try encoder.encode(backup)
        let url = StorageLocation.exports.appendingPathComponent(String(localized: "PetSitter Backup \(Self.dayKey())") + ".json")
        try data.write(to: url, options: .atomic)
        return url
    }

    func restore(from url: URL) throws -> Int {
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        let data = try Data(contentsOf: url)
        let backup = try decoder.decode(BackupFile.self, from: data)
        for (name, data) in backup.photos {
            PhotoStore.write(data: data, named: name)
        }
        for pet in backup.pets {
            if let index = pets.firstIndex(where: { $0.id == pet.id }) {
                pets[index] = pet
            } else {
                pets.append(pet)
            }
        }
        for session in backup.sessions where !sessions.contains(where: { $0.id == session.id }) {
            sessions.append(session)
        }
        if settings.ownerName.isEmpty { settings = backup.settings }
        savePets()
        saveSessions()
        return backup.pets.count
    }

    func eraseEverything() {
        pets = []
        sessions = []
        completions = [:]
        settings = AppSettings()
        PhotoStore.deleteAll()
        savePets()
        saveSessions()
        saveCompletions()
    }

    #if DEBUG
    /// Debug only: seeds the sample pets for screenshots (`-demo` launch argument).
    func loadSamples() {
        for pet in SampleData.pets() where !pets.contains(where: { $0.name == pet.name }) {
            pets.append(pet)
        }
        savePets()
    }
    #endif
}

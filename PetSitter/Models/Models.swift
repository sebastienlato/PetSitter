import Foundation
import SwiftUI

// MARK: - Time of day

struct TimeOfDay: Codable, Hashable, Comparable {
    var hour: Int
    var minute: Int

    init(hour: Int, minute: Int = 0) {
        self.hour = hour
        self.minute = minute
    }

    init(date: Date) {
        let c = Calendar.current.dateComponents([.hour, .minute], from: date)
        self.hour = c.hour ?? 0
        self.minute = c.minute ?? 0
    }

    var totalMinutes: Int { hour * 60 + minute }

    func date(on day: Date = .now) -> Date {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    var formatted: String { date().formatted(date: .omitted, time: .shortened) }

    static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool { lhs.totalMinutes < rhs.totalMinutes }

    static var now: TimeOfDay { TimeOfDay(date: .now) }
}

// MARK: - Enums

enum Species: String, Codable, CaseIterable, Identifiable {
    case dog, cat, rabbit, bird, fish, other
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .dog: "dog.fill"
        case .cat: "cat.fill"
        case .rabbit: "hare.fill"
        case .bird: "bird.fill"
        case .fish: "fish.fill"
        case .other: "pawprint.fill"
        }
    }

    var label: String {
        switch self {
        case .dog: String(localized: "Dog")
        case .cat: String(localized: "Cat")
        case .rabbit: String(localized: "Rabbit")
        case .bird: String(localized: "Bird")
        case .fish: String(localized: "Fish")
        case .other: String(localized: "Other pet")
        }
    }
}

enum Sex: String, Codable, CaseIterable, Identifiable {
    case male, female, unknown
    var id: String { rawValue }
    var label: String {
        switch self {
        case .male: String(localized: "Male")
        case .female: String(localized: "Female")
        case .unknown: String(localized: "Unknown")
        }
    }
    var symbol: String {
        switch self {
        case .male: "m.circle.fill"
        case .female: "f.circle.fill"
        case .unknown: "questionmark.circle.fill"
        }
    }
}

enum Compatibility: String, Codable, CaseIterable, Identifiable {
    case unknown, yes, caution, no
    var id: String { rawValue }
    var label: String {
        switch self {
        case .unknown: String(localized: "Unknown")
        case .yes: String(localized: "Great")
        case .caution: String(localized: "With care")
        case .no: String(localized: "No")
        }
    }
    var color: Color {
        switch self {
        case .unknown: Palette.inkTertiary
        case .yes: Palette.success
        case .caution: Palette.warning
        case .no: Palette.danger
        }
    }
    var symbol: String {
        switch self {
        case .unknown: "questionmark"
        case .yes: "checkmark"
        case .caution: "exclamationmark"
        case .no: "xmark"
        }
    }
}

enum RoutineKind: String, Codable, CaseIterable, Identifiable {
    case wake, walk, potty, play, nap, grooming, bedtime, other
    var id: String { rawValue }

    var label: String {
        switch self {
        case .wake: String(localized: "Wake up")
        case .walk: String(localized: "Walk")
        case .potty: String(localized: "Bathroom break")
        case .play: String(localized: "Playtime")
        case .nap: String(localized: "Nap")
        case .grooming: String(localized: "Grooming")
        case .bedtime: String(localized: "Bedtime")
        case .other: String(localized: "Other")
        }
    }

    var symbol: String {
        switch self {
        case .wake: "sunrise.fill"
        case .walk: "figure.walk"
        case .potty: "leaf.fill"
        case .play: "tennisball.fill"
        case .nap: "moon.zzz.fill"
        case .grooming: "sparkles"
        case .bedtime: "bed.double.fill"
        case .other: "star.fill"
        }
    }

    var color: Color {
        switch self {
        case .wake: Color(hex: 0xF5A524)
        case .walk: Color(hex: 0x2FB67C)
        case .potty: Color(hex: 0x6BBF59)
        case .play: Color(hex: 0x3D8BFF)
        case .nap: Color(hex: 0x8B5CF6)
        case .grooming: Color(hex: 0xEC4899)
        case .bedtime: Color(hex: 0x5B5FC7)
        case .other: Color(hex: 0x9C8574)
        }
    }
}

enum ContactRole: String, Codable, CaseIterable, Identifiable {
    case owner, backup, vet, emergencyVet, other
    var id: String { rawValue }

    var label: String {
        switch self {
        case .owner: String(localized: "Owner")
        case .backup: String(localized: "Backup contact")
        case .vet: String(localized: "Veterinarian")
        case .emergencyVet: String(localized: "Emergency clinic")
        case .other: String(localized: "Other")
        }
    }

    var symbol: String {
        switch self {
        case .owner: "person.crop.circle.fill"
        case .backup: "person.2.fill"
        case .vet: "stethoscope"
        case .emergencyVet: "cross.case.fill"
        case .other: "person.fill"
        }
    }

    var color: Color {
        switch self {
        case .owner: Palette.ember
        case .backup: Palette.sky
        case .vet: Palette.success
        case .emergencyVet: Palette.danger
        case .other: Palette.violet
        }
    }
}

// MARK: - Pet sections

struct PetPhoto: Codable, Hashable, Identifiable {
    var id = UUID()
    var fileName: String
    var caption: String = ""
}

struct Meal: Codable, Hashable, Identifiable {
    var id = UUID()
    var time: TimeOfDay
    var label: String
    var amount: String
}

struct Feeding: Codable, Hashable {
    var foodBrand: String = ""
    var portionNotes: String = ""
    var meals: [Meal] = []
    var treats: String = ""
    var forbiddenFoods: String = ""
    var foodPhotoFileName: String? = nil

    var isEmpty: Bool {
        foodBrand.isEmpty && portionNotes.isEmpty && meals.isEmpty && treats.isEmpty && forbiddenFoods.isEmpty
    }
}

struct Medication: Codable, Hashable, Identifiable {
    var id = UUID()
    var name: String = ""
    var dosage: String = ""
    var times: [TimeOfDay] = []
    var instructions: String = ""
    var withFood: Bool = false
    var photoFileName: String? = nil
}

struct RoutineItem: Codable, Hashable, Identifiable {
    var id = UUID()
    var time: TimeOfDay
    var kind: RoutineKind
    var title: String = ""
    var notes: String = ""

    var displayTitle: String { title.isEmpty ? kind.label : title }
}

struct Health: Codable, Hashable {
    var conditions: String = ""
    var allergies: String = ""
    var restrictions: String = ""
    var specialCare: String = ""

    var isEmpty: Bool { conditions.isEmpty && allergies.isEmpty && restrictions.isEmpty && specialCare.isEmpty }
}

struct Behavior: Codable, Hashable {
    var personality: String = ""
    var fears: String = ""
    var favoriteThings: String = ""
    var commands: String = ""
    var goodWithKids: Compatibility = .unknown
    var goodWithDogs: Compatibility = .unknown
    var goodWithCats: Compatibility = .unknown

    var isEmpty: Bool {
        personality.isEmpty && fears.isEmpty && favoriteThings.isEmpty && commands.isEmpty
            && goodWithKids == .unknown && goodWithDogs == .unknown && goodWithCats == .unknown
    }
}

struct EmergencyContact: Codable, Hashable, Identifiable {
    var id = UUID()
    var role: ContactRole = .owner
    var name: String = ""
    var phone: String = ""
    var email: String = ""
    var address: String = ""
    var notes: String = ""
}

// MARK: - Pet

struct Pet: Codable, Hashable, Identifiable {
    var id = UUID()
    var name: String = ""
    var species: Species = .dog
    var breed: String = ""
    var birthday: Date? = nil
    var weightKg: Double? = nil
    var sex: Sex = .unknown
    var microchip: String = ""
    var theme: PetTheme = .sunset
    var photoFileName: String? = nil
    var gallery: [PetPhoto] = []
    var feeding = Feeding()
    var medications: [Medication] = []
    var routine: [RoutineItem] = []
    var health = Health()
    var behavior = Behavior()
    var contacts: [EmergencyContact] = []
    var instructions: String = ""
    var createdAt = Date()
    var updatedAt = Date()

    var displayName: String { name.isEmpty ? String(localized: "New pet") : name }

    var ageText: String? {
        guard let birthday else { return nil }
        let c = Calendar.current.dateComponents([.year, .month], from: birthday, to: .now)
        let years = c.year ?? 0
        let months = c.month ?? 0
        if years >= 1 { return String(localized: "\(years) years old") }
        if months >= 1 { return String(localized: "\(months) months old") }
        return String(localized: "Newborn")
    }

    var shortAge: String? {
        guard let birthday else { return nil }
        let c = Calendar.current.dateComponents([.year, .month], from: birthday, to: .now)
        if let y = c.year, y >= 1 { return String(localized: "\(y) yr") }
        return String(localized: "\(c.month ?? 0) mo")
    }

    var weightText: String? {
        guard let weightKg, weightKg > 0 else { return nil }
        let formatted = weightKg.formatted(.number.precision(.fractionLength(0...1)))
        return "\(formatted) kg"
    }

    var subtitle: String {
        [breed.isEmpty ? species.label : breed, ageText].compactMap { $0 }.joined(separator: " · ")
    }

    /// Things a sitter must not miss: allergies, conditions, meds, fears.
    var alerts: [String] {
        var out: [String] = []
        if !health.allergies.isEmpty { out.append(String(localized: "Allergies: \(health.allergies)")) }
        if !feeding.forbiddenFoods.isEmpty { out.append(String(localized: "Never feed: \(feeding.forbiddenFoods)")) }
        if !medications.isEmpty {
            let names = medications.map { $0.name }.filter { !$0.isEmpty }.joined(separator: ", ")
            out.append(String(localized: "Medication required: \(names)"))
        }
        if !health.conditions.isEmpty { out.append(String(localized: "Condition: \(health.conditions)")) }
        if !health.restrictions.isEmpty { out.append(String(localized: "Restrictions: \(health.restrictions)")) }
        return out
    }

    /// The chronological daily schedule: meals, medication and routine combined.
    var timeline: [TimelineEntry] {
        var entries: [TimelineEntry] = []
        for meal in feeding.meals {
            entries.append(TimelineEntry(
                id: "meal-\(meal.id)", petID: id, time: meal.time, kind: .meal,
                title: meal.label.isEmpty ? String(localized: "Meal") : meal.label,
                detail: meal.amount, symbol: "fork.knife", color: Color(hex: 0xFF8A3D)
            ))
        }
        for med in medications {
            for (index, time) in med.times.enumerated() {
                entries.append(TimelineEntry(
                    id: "med-\(med.id)-\(index)", petID: id, time: time, kind: .medication,
                    title: med.name.isEmpty ? String(localized: "Medication") : med.name,
                    detail: [med.dosage, med.withFood ? String(localized: "with food") : ""].filter { !$0.isEmpty }.joined(separator: " · "),
                    symbol: "pills.fill", color: Color(hex: 0xE5484D)
                ))
            }
        }
        for item in routine {
            entries.append(TimelineEntry(
                id: "routine-\(item.id)", petID: id, time: item.time, kind: .routine,
                title: item.displayTitle, detail: item.notes,
                symbol: item.kind.symbol, color: item.kind.color
            ))
        }
        return entries.sorted { $0.time < $1.time }
    }

    var allPhotoFileNames: [String] {
        var names: [String] = []
        if let photoFileName { names.append(photoFileName) }
        names += gallery.map(\.fileName)
        if let f = feeding.foodPhotoFileName { names.append(f) }
        names += medications.compactMap(\.photoFileName)
        return names
    }
}

struct TimelineEntry: Identifiable, Hashable {
    enum Kind: String { case meal, medication, routine }

    let id: String
    let petID: UUID
    let time: TimeOfDay
    let kind: Kind
    let title: String
    let detail: String
    let symbol: String
    let color: Color

    static func == (lhs: TimelineEntry, rhs: TimelineEntry) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Sharing

struct ShareOptions: Codable, Hashable {
    var includePhotos = true
    var includeFeeding = true
    var includeMedication = true
    var includeSchedule = true
    var includeHealth = true
    var includeBehavior = true
    var includeContacts = true
    var includeInstructions = true
    var includeIdentification = true
}

enum ShareFormat: String, CaseIterable, Identifiable {
    case passport, card, text
    var id: String { rawValue }

    var title: String {
        switch self {
        case .passport: String(localized: "Care Passport")
        case .card: String(localized: "Quick Card")
        case .text: String(localized: "Plain Text")
        }
    }

    var subtitle: String {
        switch self {
        case .passport: String(localized: "Beautiful PDF with photos")
        case .card: String(localized: "Image for any messenger")
        case .text: String(localized: "Paste anywhere")
        }
    }

    var symbol: String {
        switch self {
        case .passport: "doc.richtext.fill"
        case .card: "photo.fill.on.rectangle.fill"
        case .text: "text.alignleft"
        }
    }
}

// MARK: - Sitting sessions

struct SittingSession: Codable, Hashable, Identifiable {
    var id = UUID()
    var title: String = ""
    var petIDs: [UUID] = []
    var start: Date = Calendar.current.startOfDay(for: .now)
    var end: Date = Calendar.current.date(byAdding: .day, value: 2, to: Calendar.current.startOfDay(for: .now)) ?? .now
    var sitterName: String = ""
    var sitterPhone: String = ""
    var notes: String = ""
    var options = ShareOptions()
    var createdAt = Date()

    enum Status { case upcoming, active, past }

    var status: Status {
        let now = Date.now
        let endOfLastDay = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: end)) ?? end
        if now < start { return .upcoming }
        if now >= endOfLastDay { return .past }
        return .active
    }

    var dateRangeText: String {
        let sameYear = Calendar.current.isDate(start, equalTo: end, toGranularity: .year)
        let style = Date.FormatStyle().month(.abbreviated).day()
        if Calendar.current.isDate(start, inSameDayAs: end) {
            return start.formatted(Date.FormatStyle().weekday(.wide).month(.abbreviated).day())
        }
        let startText = sameYear ? start.formatted(style) : start.formatted(date: .abbreviated, time: .omitted)
        return "\(startText) – \(end.formatted(date: .abbreviated, time: .omitted))"
    }

    var nights: Int {
        max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: start), to: Calendar.current.startOfDay(for: end)).day ?? 0)
    }

    var displayTitle: String { title.isEmpty ? String(localized: "Sitting session") : title }
}

// MARK: - Settings

struct AppSettings: Codable, Hashable {
    var ownerName: String = ""
    var ownerPhone: String = ""
    var ownerEmail: String = ""
    var appLockEnabled: Bool = false
}

// MARK: - Backup

struct BackupFile: Codable {
    var version: Int = 1
    var createdAt = Date()
    var pets: [Pet]
    var sessions: [SittingSession]
    var settings: AppSettings
    var photos: [String: Data]
}

// MARK: - Forward-compatible decoding (must stay in this file: CodingKeys are file-private)
// Forward-compatible decoding.
//
// Every stored type decodes field by field and falls back to its default when a key is
// missing or unreadable. Adding a property in a future update therefore never makes
// older saved data (or older backups) fail to load. When you add a property to one of
// these types, add a matching line here.

extension KeyedDecodingContainer {
    func value<T: Decodable>(_ key: Key, default fallback: T) -> T {
        (try? decodeIfPresent(T.self, forKey: key)) ?? fallback
    }
}

extension TimeOfDay {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(hour: c.value(.hour, default: 8), minute: c.value(.minute, default: 0))
    }
}

extension PetPhoto {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(id: c.value(.id, default: UUID()),
                  fileName: try c.decode(String.self, forKey: .fileName),
                  caption: c.value(.caption, default: ""))
    }
}

extension Meal {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(id: c.value(.id, default: UUID()),
                  time: c.value(.time, default: TimeOfDay(hour: 8)),
                  label: c.value(.label, default: ""),
                  amount: c.value(.amount, default: ""))
    }
}

extension Feeding {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = Feeding()
        self.init(foodBrand: c.value(.foodBrand, default: d.foodBrand),
                  portionNotes: c.value(.portionNotes, default: d.portionNotes),
                  meals: c.value(.meals, default: d.meals),
                  treats: c.value(.treats, default: d.treats),
                  forbiddenFoods: c.value(.forbiddenFoods, default: d.forbiddenFoods),
                  foodPhotoFileName: c.value(.foodPhotoFileName, default: d.foodPhotoFileName))
    }
}

extension Medication {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = Medication()
        self.init(id: c.value(.id, default: UUID()),
                  name: c.value(.name, default: d.name),
                  dosage: c.value(.dosage, default: d.dosage),
                  times: c.value(.times, default: d.times),
                  instructions: c.value(.instructions, default: d.instructions),
                  withFood: c.value(.withFood, default: d.withFood),
                  photoFileName: c.value(.photoFileName, default: d.photoFileName))
    }
}

extension RoutineItem {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(id: c.value(.id, default: UUID()),
                  time: c.value(.time, default: TimeOfDay(hour: 12)),
                  kind: c.value(.kind, default: RoutineKind.other),
                  title: c.value(.title, default: ""),
                  notes: c.value(.notes, default: ""))
    }
}

extension Health {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(conditions: c.value(.conditions, default: ""),
                  allergies: c.value(.allergies, default: ""),
                  restrictions: c.value(.restrictions, default: ""),
                  specialCare: c.value(.specialCare, default: ""))
    }
}

extension Behavior {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(personality: c.value(.personality, default: ""),
                  fears: c.value(.fears, default: ""),
                  favoriteThings: c.value(.favoriteThings, default: ""),
                  commands: c.value(.commands, default: ""),
                  goodWithKids: c.value(.goodWithKids, default: Compatibility.unknown),
                  goodWithDogs: c.value(.goodWithDogs, default: Compatibility.unknown),
                  goodWithCats: c.value(.goodWithCats, default: Compatibility.unknown))
    }
}

extension EmergencyContact {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(id: c.value(.id, default: UUID()),
                  role: c.value(.role, default: ContactRole.other),
                  name: c.value(.name, default: ""),
                  phone: c.value(.phone, default: ""),
                  email: c.value(.email, default: ""),
                  address: c.value(.address, default: ""),
                  notes: c.value(.notes, default: ""))
    }
}

extension Pet {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init()
        id = try c.decode(UUID.self, forKey: .id)
        name = c.value(.name, default: name)
        species = c.value(.species, default: species)
        breed = c.value(.breed, default: breed)
        birthday = c.value(.birthday, default: birthday)
        weightKg = c.value(.weightKg, default: weightKg)
        sex = c.value(.sex, default: sex)
        microchip = c.value(.microchip, default: microchip)
        theme = c.value(.theme, default: theme)
        photoFileName = c.value(.photoFileName, default: photoFileName)
        gallery = c.value(.gallery, default: gallery)
        feeding = c.value(.feeding, default: feeding)
        medications = c.value(.medications, default: medications)
        routine = c.value(.routine, default: routine)
        health = c.value(.health, default: health)
        behavior = c.value(.behavior, default: behavior)
        contacts = c.value(.contacts, default: contacts)
        instructions = c.value(.instructions, default: instructions)
        createdAt = c.value(.createdAt, default: createdAt)
        updatedAt = c.value(.updatedAt, default: updatedAt)
    }
}

extension ShareOptions {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init()
        includePhotos = c.value(.includePhotos, default: true)
        includeFeeding = c.value(.includeFeeding, default: true)
        includeMedication = c.value(.includeMedication, default: true)
        includeSchedule = c.value(.includeSchedule, default: true)
        includeHealth = c.value(.includeHealth, default: true)
        includeBehavior = c.value(.includeBehavior, default: true)
        includeContacts = c.value(.includeContacts, default: true)
        includeInstructions = c.value(.includeInstructions, default: true)
        includeIdentification = c.value(.includeIdentification, default: true)
    }
}

extension SittingSession {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init()
        id = try c.decode(UUID.self, forKey: .id)
        title = c.value(.title, default: title)
        petIDs = c.value(.petIDs, default: petIDs)
        start = c.value(.start, default: start)
        end = c.value(.end, default: end)
        sitterName = c.value(.sitterName, default: sitterName)
        sitterPhone = c.value(.sitterPhone, default: sitterPhone)
        notes = c.value(.notes, default: notes)
        options = c.value(.options, default: options)
        createdAt = c.value(.createdAt, default: createdAt)
    }
}

extension AppSettings {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init()
        ownerName = c.value(.ownerName, default: "")
        ownerPhone = c.value(.ownerPhone, default: "")
        ownerEmail = c.value(.ownerEmail, default: "")
        appLockEnabled = c.value(.appLockEnabled, default: false)
    }
}

import PDFKit
import SwiftUI
import UIKit

struct ExportResult {
    var urls: [URL] = []
    var text: String? = nil
    var previews: [UIImage] = []
}

/// Generates everything the sitter receives, entirely on device.
enum ExportService {
    // MARK: Entry point

    static func export(format: ShareFormat, pets: [Pet], options: ShareOptions, session: SittingSession?, store: PetStore) -> ExportResult {
        let generatedAt = Date()
        switch format {
        case .passport:
            guard let url = passportPDF(pets: pets, options: options, session: session, store: store, generatedAt: generatedAt) else {
                return ExportResult()
            }
            return ExportResult(urls: [url], previews: pdfThumbnails(url))
        case .card:
            var result = ExportResult()
            for pet in pets {
                let view = CareCardView(pet: pet, contacts: store.contacts(for: pet), session: session, options: options, generatedAt: generatedAt)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 3
                guard let image = renderer.uiImage, let data = image.pngData() else { continue }
                let url = StorageLocation.exports.appendingPathComponent("\(fileSafe(pet.displayName)) – \(String(localized: "Care Card")).png")
                try? data.write(to: url, options: .atomic)
                result.urls.append(url)
                result.previews.append(image)
            }
            return result
        case .text:
            return ExportResult(text: plainText(pets: pets, options: options, session: session, store: store, generatedAt: generatedAt))
        }
    }

    // MARK: PDF passport

    private enum Page {
        case cover
        case content(blocks: [AnyView], pet: Pet)
    }

    static func passportPDF(pets: [Pet], options: ShareOptions, session: SittingSession?, store: PetStore, generatedAt: Date) -> URL? {
        var pages: [Page] = []
        if session != nil { pages.append(.cover) }

        for pet in pets {
            var current: [AnyView] = []
            var used: CGFloat = 0
            func place(_ view: AnyView, height: CGFloat) {
                used = current.isEmpty ? height : used + PS.blockSpacing + height
                current.append(view)
            }
            func flush() {
                if !current.isEmpty { pages.append(.content(blocks: current, pet: pet)) }
                current = []
                used = 0
            }
            var queue = blocks(for: pet, options: options, contacts: store.contacts(for: pet))
            while !queue.isEmpty {
                let spec = queue.removeFirst()
                let remaining = current.isEmpty ? PS.contentBudget : PS.contentBudget - used - PS.blockSpacing
                switch spec {
                case .view(let view):
                    let height = measure(view)
                    if height > remaining, !current.isEmpty { flush() }
                    place(view, height: height)
                case .schedule(let entries, let start):
                    let full = scheduleView(entries, start: start)
                    let height = measure(full)
                    if height <= remaining {
                        place(full, height: height)
                        continue
                    }
                    // Fill the rest of the page with as many rows as fit, continue on the next page.
                    var split: Int?
                    var k = entries.count - 1
                    while k >= 3 {
                        if measure(scheduleView(Array(entries.prefix(k)), start: start)) <= remaining { split = k; break }
                        k -= 1
                    }
                    if let split {
                        let view = scheduleView(Array(entries.prefix(split)), start: start)
                        place(view, height: measure(view))
                        flush()
                        queue.insert(.schedule(Array(entries.dropFirst(split)), start: start + split), at: 0)
                    } else if !current.isEmpty {
                        flush()
                        queue.insert(spec, at: 0)
                    } else {
                        place(full, height: height)
                    }
                }
            }
            flush()
        }

        let title = pets.map(\.displayName).formatted(.list(type: .and))
        let data = NSMutableData()
        var mediaBox = CGRect(origin: .zero, size: PS.pageSize)
        let info: [String: Any] = [
            kCGPDFContextTitle as String: "\(title) – \(String(localized: "Care Passport"))",
            kCGPDFContextCreator as String: "PetSitter",
        ]
        guard let consumer = CGDataConsumer(data: data as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &mediaBox, info as CFDictionary) else { return nil }

        let owner = store.contacts(for: pets.first ?? Pet()).first { $0.role == .owner }
        for (index, page) in pages.enumerated() {
            let view: AnyView
            switch page {
            case .cover:
                guard let session else { continue }
                view = AnyView(SessionCoverPage(session: session, pets: pets, owner: owner, options: options,
                                                generatedAt: generatedAt, pageCount: pages.count))
            case .content(let blocks, let pet):
                view = AnyView(PassportPage(blocks: blocks, pageNumber: index + 1, pageCount: pages.count,
                                            title: pet.displayName, theme: pet.theme, generatedAt: generatedAt))
            }
            let renderer = ImageRenderer(content: view)
            renderer.proposedSize = ProposedViewSize(PS.pageSize)
            renderer.render { _, draw in
                context.beginPDFPage(nil)
                draw(context)
                context.endPDFPage()
            }
        }
        context.closePDF()

        let url = StorageLocation.exports.appendingPathComponent("\(fileSafe(title)) – \(String(localized: "Care Passport")).pdf")
        do {
            try (data as Data).write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    private enum BlockSpec {
        case view(AnyView)
        case schedule([TimelineEntry], start: Int)
    }

    private static func scheduleView(_ entries: [TimelineEntry], start: Int) -> AnyView {
        AnyView(PassportScheduleBlock(entries: entries, showHeader: start == 0, startIndex: start))
    }

    private static func blocks(for pet: Pet, options: ShareOptions, contacts: [EmergencyContact]) -> [BlockSpec] {
        var blocks: [BlockSpec] = [.view(AnyView(PassportHeroBlock(pet: pet, options: options)))]

        var alerts: [String] = []
        if options.includeHealth, !pet.health.allergies.isEmpty { alerts.append(String(localized: "Allergies: \(pet.health.allergies)")) }
        if options.includeFeeding, !pet.feeding.forbiddenFoods.isEmpty { alerts.append(String(localized: "Never feed: \(pet.feeding.forbiddenFoods)")) }
        if options.includeMedication, !pet.medications.isEmpty {
            let names = pet.medications.map(\.name).filter { !$0.isEmpty }.joined(separator: ", ")
            alerts.append(String(localized: "Medication required: \(names) — see schedule"))
        }
        if options.includeHealth, !pet.health.conditions.isEmpty { alerts.append(String(localized: "Condition: \(pet.health.conditions)")) }
        if options.includeHealth, !pet.health.restrictions.isEmpty { alerts.append(String(localized: "Restrictions: \(pet.health.restrictions)")) }
        if !alerts.isEmpty { blocks.append(.view(AnyView(PassportAlertBlock(alerts: alerts)))) }

        if options.includeSchedule {
            let entries = pet.timeline.filter { entry in
                switch entry.kind {
                case .meal: options.includeFeeding
                case .medication: options.includeMedication
                case .routine: true
                }
            }
            if !entries.isEmpty { blocks.append(.schedule(entries, start: 0)) }
        }

        if options.includeFeeding, !pet.feeding.isEmpty {
            blocks.append(.view(AnyView(PassportFeedingBlock(feeding: pet.feeding, includePhotos: options.includePhotos))))
        }
        if options.includeMedication {
            for (index, med) in pet.medications.enumerated() {
                blocks.append(.view(AnyView(PassportMedicationBlock(medication: med, showHeader: index == 0, includePhotos: options.includePhotos))))
            }
        }
        if options.includeHealth, !pet.health.isEmpty {
            blocks.append(.view(AnyView(PassportHealthBlock(health: pet.health))))
        }
        if options.includeBehavior, !pet.behavior.isEmpty {
            blocks.append(.view(AnyView(PassportBehaviorBlock(behavior: pet.behavior))))
        }
        if options.includeContacts, !contacts.isEmpty {
            blocks.append(.view(AnyView(PassportContactsBlock(contacts: contacts))))
        }
        if options.includeInstructions, !pet.instructions.isEmpty {
            blocks.append(.view(AnyView(PassportTextBlock(title: String(localized: "Special instructions"), symbol: "note.text",
                                                          color: EditorSection.instructions.color, text: pet.instructions, highlighted: true))))
        }
        if options.includePhotos, !pet.gallery.isEmpty {
            for start in stride(from: 0, to: pet.gallery.count, by: 3) {
                let row = Array(pet.gallery[start..<min(start + 3, pet.gallery.count)])
                blocks.append(.view(AnyView(PassportGalleryBlock(photos: row, showHeader: start == 0))))
            }
        }
        return blocks
    }

    private static func measure(_ view: AnyView) -> CGFloat {
        let renderer = ImageRenderer(content: view.frame(width: PS.contentWidth).environment(\.colorScheme, .light))
        renderer.proposedSize = ProposedViewSize(width: PS.contentWidth, height: nil)
        var height: CGFloat = 0
        renderer.render { size, _ in height = size.height }
        return height
    }

    static func pdfThumbnails(_ url: URL) -> [UIImage] {
        guard let document = PDFDocument(url: url) else { return [] }
        return (0..<document.pageCount).compactMap { index in
            document.page(at: index)?.thumbnail(of: CGSize(width: 612, height: 792), for: .mediaBox)
        }
    }

    // MARK: Plain text

    static func plainText(pets: [Pet], options: ShareOptions, session: SittingSession?, store: PetStore, generatedAt: Date) -> String {
        var lines: [String] = []
        let divider = ["", "━━━━━━━━━━━━━━", ""]
        func heading(_ emoji: String, _ title: String) -> [String] { ["", "\(emoji) \(title.uppercased())"] }

        if let session {
            lines.append("🗓 \(session.displayTitle.uppercased())")
            lines.append(session.dateRangeText + (session.sitterName.isEmpty ? "" : " · " + String(localized: "for \(session.sitterName)")))
            if !session.notes.isEmpty {
                lines += ["", "⭐️ " + String(localized: "Notes for this stay"), session.notes]
            }
            lines += divider
        }

        for (index, pet) in pets.enumerated() {
            if index > 0 { lines += divider }
            lines.append("🐾 \(pet.displayName.uppercased())")
            var facts = [pet.subtitle]
            if let w = pet.weightText { facts.append(w) }
            if pet.sex != .unknown { facts.append(pet.sex.label) }
            lines.append(facts.joined(separator: " · "))
            if options.includeIdentification, !pet.microchip.isEmpty { lines.append(String(localized: "Microchip: \(pet.microchip)")) }

            var alerts: [String] = []
            if options.includeHealth, !pet.health.allergies.isEmpty { alerts.append(String(localized: "Allergies: \(pet.health.allergies)")) }
            if options.includeFeeding, !pet.feeding.forbiddenFoods.isEmpty { alerts.append(String(localized: "Never feed: \(pet.feeding.forbiddenFoods)")) }
            if options.includeHealth, !pet.health.conditions.isEmpty { alerts.append(String(localized: "Condition: \(pet.health.conditions)")) }
            if !alerts.isEmpty {
                lines += heading("⚠️", String(localized: "Important")) + alerts.map { "• \($0)" }
            }

            if options.includeSchedule {
                let entries = pet.timeline.filter { e in
                    switch e.kind {
                    case .meal: options.includeFeeding
                    case .medication: options.includeMedication
                    case .routine: true
                    }
                }
                if !entries.isEmpty {
                    lines += heading("🕐", String(localized: "Daily schedule"))
                    lines += entries.map { "\($0.time.formatted) — \($0.title)\($0.detail.isEmpty ? "" : " (\($0.detail))")" }
                }
            }

            if options.includeFeeding, !pet.feeding.isEmpty {
                lines += heading("🍽", String(localized: "Feeding"))
                if !pet.feeding.foodBrand.isEmpty { lines.append(String(localized: "Food: \(pet.feeding.foodBrand)")) }
                if !pet.feeding.portionNotes.isEmpty { lines.append(String(localized: "Portions: \(pet.feeding.portionNotes)")) }
                if !pet.feeding.treats.isEmpty { lines.append(String(localized: "Treats: \(pet.feeding.treats)")) }
            }

            if options.includeMedication, !pet.medications.isEmpty {
                lines += heading("💊", String(localized: "Medication"))
                for med in pet.medications {
                    let times = med.times.sorted().map(\.formatted).formatted(.list(type: .and))
                    var line = "• " + [med.name, med.dosage].filter { !$0.isEmpty }.joined(separator: " ")
                    if !times.isEmpty { line += " — " + String(localized: "at \(times)") }
                    if med.withFood { line += ", " + String(localized: "with food") }
                    lines.append(line)
                    if !med.instructions.isEmpty { lines.append("  \(med.instructions)") }
                }
            }

            if options.includeHealth, !pet.health.restrictions.isEmpty || !pet.health.specialCare.isEmpty {
                lines += heading("❤️", String(localized: "Health"))
                if !pet.health.restrictions.isEmpty { lines.append(String(localized: "Restrictions: \(pet.health.restrictions)")) }
                if !pet.health.specialCare.isEmpty { lines.append(String(localized: "Special care: \(pet.health.specialCare)")) }
            }

            if options.includeBehavior, !pet.behavior.isEmpty {
                lines += heading("😊", String(localized: "Personality"))
                if !pet.behavior.personality.isEmpty { lines.append(pet.behavior.personality) }
                if !pet.behavior.fears.isEmpty { lines.append(String(localized: "Fears: \(pet.behavior.fears)")) }
                if !pet.behavior.favoriteThings.isEmpty { lines.append(String(localized: "Loves: \(pet.behavior.favoriteThings)")) }
                if !pet.behavior.commands.isEmpty { lines.append(String(localized: "Commands: \(pet.behavior.commands)")) }
                lines.append(String(localized: "Children: \(pet.behavior.goodWithKids.label) · Dogs: \(pet.behavior.goodWithDogs.label) · Cats: \(pet.behavior.goodWithCats.label)"))
            }

            if options.includeContacts {
                let contacts = store.contacts(for: pet)
                if !contacts.isEmpty {
                    lines += heading("📞", String(localized: "Emergency contacts"))
                    lines += contacts.map { "• \($0.role.label): \([$0.name, $0.phone].filter { !$0.isEmpty }.joined(separator: " — "))" }
                }
            }

            if options.includeInstructions, !pet.instructions.isEmpty {
                lines += heading("📝", String(localized: "Special instructions")) + [pet.instructions]
            }
        }

        lines += ["", "—", String(localized: "Shared with PetSitter · \(generatedAt.formatted(date: .abbreviated, time: .shortened))")]
        return lines.joined(separator: "\n")
    }

    private static func fileSafe(_ name: String) -> String {
        let cleaned = name.components(separatedBy: CharacterSet(charactersIn: "/\\:?%*|\"<>")).joined(separator: "-")
        return cleaned.isEmpty ? String(localized: "Pet") : cleaned
    }
}

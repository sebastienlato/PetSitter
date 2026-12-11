import SwiftUI

/// A compact, phone-friendly summary image of one pet, perfect for a text message.
struct CareCardView: View {
    var pet: Pet
    var contacts: [EmergencyContact]
    var session: SittingSession?
    var options: ShareOptions
    var generatedAt: Date

    static let width: CGFloat = 390

    var body: some View {
        VStack(spacing: 0) {
            hero
            VStack(alignment: .leading, spacing: 16) {
                if let session {
                    HStack(spacing: 10) {
                        Image(systemName: "calendar")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Palette.ember)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(session.displayTitle).font(.rounded(size: 13, weight: .heavy)).foregroundStyle(PS.ink)
                            Text(session.dateRangeText + (session.sitterName.isEmpty ? "" : " · " + String(localized: "for \(session.sitterName)")))
                                .font(.rounded(size: 11, weight: .medium)).foregroundStyle(PS.secondary)
                        }
                    }
                    if !session.notes.isEmpty {
                        Text(session.notes)
                            .font(.rounded(size: 11.5, weight: .medium))
                            .foregroundStyle(PS.ink)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(hex: 0xF5A524).opacity(0.12)))
                    }
                }

                let alerts = filteredAlerts
                if !alerts.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        label(String(localized: "MUST KNOW"), PS.danger)
                        ForEach(alerts, id: \.self) { alert in
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Image(systemName: "exclamationmark.circle.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(PS.danger)
                                Text(alert).font(.rounded(size: 12, weight: .semibold)).foregroundStyle(PS.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(PS.danger.opacity(0.07)))
                }

                let schedule = filteredTimeline
                if options.includeSchedule, !schedule.isEmpty {
                    VStack(alignment: .leading, spacing: 7) {
                        label(String(localized: "DAILY SCHEDULE"), EditorSection.routine.color)
                        ForEach(schedule.prefix(12)) { entry in
                            HStack(spacing: 9) {
                                Text(entry.time.formatted)
                                    .font(.rounded(size: 11.5, weight: .heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(PS.ink)
                                    .frame(width: 62, alignment: .trailing)
                                Image(systemName: entry.symbol)
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 18, height: 18)
                                    .background(Circle().fill(entry.color))
                                Text(entry.title + (entry.detail.isEmpty || entry.kind == .routine ? "" : " · \(entry.detail)"))
                                    .font(.rounded(size: 11.5, weight: .semibold))
                                    .foregroundStyle(PS.ink)
                                    .lineLimit(1)
                            }
                        }
                        if schedule.count > 12 {
                            Text("+ \(schedule.count - 12) more in the care passport")
                                .font(.rounded(size: 10, weight: .medium)).foregroundStyle(PS.tertiary)
                                .padding(.leading, 71)
                        }
                    }
                }

                if options.includeFeeding, !pet.feeding.foodBrand.isEmpty {
                    HStack(alignment: .top, spacing: 9) {
                        Image(systemName: "fork.knife").font(.system(size: 12, weight: .bold)).foregroundStyle(EditorSection.feeding.color)
                            .frame(width: 18)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(pet.feeding.foodBrand).font(.rounded(size: 12, weight: .bold)).foregroundStyle(PS.ink)
                            if !pet.feeding.portionNotes.isEmpty {
                                Text(pet.feeding.portionNotes).font(.rounded(size: 10.5, weight: .medium)).foregroundStyle(PS.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }

                if options.includeContacts, !keyContacts.isEmpty {
                    VStack(alignment: .leading, spacing: 7) {
                        label(String(localized: "IN CASE OF EMERGENCY"), EditorSection.contacts.color)
                        ForEach(keyContacts) { contact in
                            HStack(spacing: 9) {
                                Image(systemName: contact.role.symbol)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(contact.role.color)
                                    .frame(width: 22, height: 22)
                                    .background(Circle().fill(contact.role.color.opacity(0.12)))
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(contact.role.label).font(.rounded(size: 9.5, weight: .bold)).foregroundStyle(PS.tertiary)
                                    Text(contact.name.isEmpty ? contact.role.label : contact.name)
                                        .font(.rounded(size: 11.5, weight: .bold)).foregroundStyle(PS.ink).lineLimit(1)
                                }
                                Spacer()
                                Text(contact.phone).font(.rounded(size: 12, weight: .heavy)).foregroundStyle(PS.ink)
                            }
                        }
                    }
                }

                HStack(spacing: 6) {
                    BrandMark(size: 16)
                    Text("Shared with PetSitter").font(.rounded(size: 10, weight: .bold)).foregroundStyle(PS.secondary)
                    Spacer()
                    Text(generatedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.rounded(size: 9.5, weight: .medium)).foregroundStyle(PS.tertiary)
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .frame(width: Self.width)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .padding(14)
        .background(LinearGradient(colors: pet.theme.pastel, startPoint: .topLeading, endPoint: .bottomTrailing))
        .environment(\.colorScheme, .light)
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            PetArtwork(fileName: options.includePhotos ? pet.photoFileName : nil, theme: pet.theme, species: pet.species, glyphScale: 0.42, glyphOffset: CGPoint(x: 0.22, y: -0.04))
                .frame(width: Self.width, height: 270)
            LinearGradient(colors: [.clear, .black.opacity(0.55)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text("CARE CARD")
                    .font(.rounded(size: 10, weight: .heavy)).tracking(2)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(Capsule().fill(.black.opacity(0.25)))
                Text(pet.displayName).font(.rounded(size: 40, weight: .heavy)).foregroundStyle(.white)
                Text([pet.subtitle, pet.weightText].compactMap { $0 }.joined(separator: " · "))
                    .font(.rounded(size: 13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.92))
            }
            .padding(20)
        }
        .frame(width: Self.width, height: 270)
        .clipped()
    }

    private func label(_ text: String, _ color: Color) -> some View {
        Text(text).font(.rounded(size: 9.5, weight: .heavy)).tracking(1.2).foregroundStyle(color)
    }

    private var filteredAlerts: [String] {
        var out: [String] = []
        if options.includeHealth, !pet.health.allergies.isEmpty { out.append(String(localized: "Allergies: \(pet.health.allergies)")) }
        if options.includeFeeding, !pet.feeding.forbiddenFoods.isEmpty { out.append(String(localized: "Never feed: \(pet.feeding.forbiddenFoods)")) }
        if options.includeMedication, !pet.medications.isEmpty {
            out.append(String(localized: "Medication:") + " " + pet.medications.map { "\($0.name) \($0.dosage)".trimmingCharacters(in: .whitespaces) }.joined(separator: ", "))
        }
        if options.includeHealth, !pet.health.conditions.isEmpty { out.append(pet.health.conditions) }
        if options.includeBehavior, !pet.behavior.fears.isEmpty { out.append(String(localized: "Afraid of: \(pet.behavior.fears)")) }
        return out
    }

    private var filteredTimeline: [TimelineEntry] {
        pet.timeline.filter { entry in
            switch entry.kind {
            case .meal: options.includeFeeding
            case .medication: options.includeMedication
            case .routine: true
            }
        }
    }

    private var keyContacts: [EmergencyContact] {
        let order: [ContactRole] = [.owner, .vet, .emergencyVet, .backup, .other]
        return contacts.filter { !$0.phone.isEmpty }
            .sorted { (order.firstIndex(of: $0.role) ?? 9) < (order.firstIndex(of: $1.role) ?? 9) }
            .prefix(3).map { $0 }
    }
}

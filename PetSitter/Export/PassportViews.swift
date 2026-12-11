import SwiftUI

/// Fixed, print-friendly styling for exported documents (always light, independent of the app's appearance).
enum PS {
    static let ink = Color(hex: 0x2A1C13)
    static let secondary = Color(hex: 0x7D6B5D)
    static let tertiary = Color(hex: 0xAE9D8F)
    static let cream = Color(hex: 0xFBF5EE)
    static let sunken = Color(hex: 0xF5EEE6)
    static let hairline = Color(hex: 0xEADFD2)
    static let danger = Color(hex: 0xD93B40)

    static let pageSize = CGSize(width: 612, height: 792) // US Letter
    static let margin: CGFloat = 36
    static var contentWidth: CGFloat { pageSize.width - margin * 2 }
    static let blockSpacing: CGFloat = 14
    /// Vertical room for blocks once header and footer are placed.
    static let contentBudget: CGFloat = 636
}

// MARK: - Page chrome

struct PassportPage: View {
    var blocks: [AnyView]
    var pageNumber: Int
    var pageCount: Int
    var title: String
    var theme: PetTheme
    var generatedAt: Date

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(theme.gradient).frame(height: 6)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 7) {
                    BrandMark(size: 18)
                    Text("PetSitter").font(.rounded(size: 11, weight: .heavy)).foregroundStyle(PS.ink)
                    Text("Care Passport").font(.rounded(size: 11, weight: .medium)).foregroundStyle(PS.secondary)
                    Spacer()
                    Text(title).font(.rounded(size: 11, weight: .bold)).foregroundStyle(theme.primary)
                }
                .frame(height: 22)
                Rectangle().fill(PS.hairline).frame(height: 1).padding(.top, 8)

                VStack(alignment: .leading, spacing: PS.blockSpacing) {
                    ForEach(blocks.indices, id: \.self) { index in
                        blocks[index]
                    }
                }
                .frame(width: PS.contentWidth, alignment: .leading)
                .padding(.top, 14)

                Spacer(minLength: 0)

                HStack {
                    Text("Generated \(generatedAt.formatted(date: .long, time: .shortened)) · This is a snapshot — ask the owner for any updates.")
                    Spacer()
                    Text("\(pageNumber) / \(pageCount)")
                }
                .font(.rounded(size: 8.5, weight: .medium))
                .foregroundStyle(PS.tertiary)
                .frame(height: 16)
            }
            .padding(.horizontal, PS.margin)
            .padding(.top, PS.margin - 6)
            .padding(.bottom, PS.margin - 12)
        }
        .frame(width: PS.pageSize.width, height: PS.pageSize.height)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }
}

struct BrandMark: View {
    var size: CGFloat

    var body: some View {
        Image(systemName: "pawprint.fill")
            .font(.system(size: size * 0.5, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(Palette.brandGradient))
    }
}

struct PassportSectionHeader: View {
    var title: String
    var symbol: String
    var color: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(color))
            Text(title)
                .font(.rounded(size: 15, weight: .heavy))
                .foregroundStyle(PS.ink)
            Rectangle().fill(PS.hairline).frame(height: 1)
        }
    }
}

struct PassportField: View {
    var label: String
    var value: String
    var valueColor: Color = PS.ink

    var body: some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                Text(label.uppercased())
                    .font(.rounded(size: 8, weight: .heavy))
                    .tracking(0.8)
                    .foregroundStyle(PS.tertiary)
                Text(value)
                    .font(.rounded(size: 11.5, weight: .medium))
                    .foregroundStyle(valueColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Blocks

struct PassportHeroBlock: View {
    var pet: Pet
    var options: ShareOptions

    var body: some View {
        HStack(alignment: .top, spacing: 22) {
            PetArtwork(fileName: options.includePhotos ? pet.photoFileName : nil, theme: pet.theme, species: pet.species, glyphScale: 0.4)
                .frame(width: 176, height: 204)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(.white, lineWidth: 4))
                .shadow(color: pet.theme.primary.opacity(0.25), radius: 10, y: 5)

            VStack(alignment: .leading, spacing: 8) {
                Text("CARE PASSPORT")
                    .font(.rounded(size: 9, weight: .heavy))
                    .tracking(2.4)
                    .foregroundStyle(pet.theme.primary)
                Text(pet.displayName)
                    .font(.rounded(size: 42, weight: .heavy))
                    .foregroundStyle(PS.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(pet.subtitle)
                    .font(.rounded(size: 13, weight: .semibold))
                    .foregroundStyle(PS.secondary)

                Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 8) {
                    GridRow {
                        fact(String(localized: "Species"), pet.species.label)
                        fact(String(localized: "Sex"), pet.sex == .unknown ? "—" : pet.sex.label)
                    }
                    GridRow {
                        fact(String(localized: "Weight"), pet.weightText ?? "—")
                        fact(String(localized: "Born"), pet.birthday?.formatted(date: .abbreviated, time: .omitted) ?? "—")
                    }
                    if options.includeIdentification, !pet.microchip.isEmpty {
                        GridRow {
                            fact(String(localized: "Microchip"), pet.microchip).gridCellColumns(2)
                        }
                    }
                }
                .padding(.top, 6)
            }
        }
        .padding(18)
        .frame(width: PS.contentWidth, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(LinearGradient(colors: pet.theme.pastel, startPoint: .topLeading, endPoint: .bottomTrailing))
        )
    }

    private func fact(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label.uppercased()).font(.rounded(size: 7.5, weight: .heavy)).tracking(0.8).foregroundStyle(PS.tertiary)
            Text(value).font(.rounded(size: 11.5, weight: .bold)).foregroundStyle(PS.ink).lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white))
    }
}

struct PassportAlertBlock: View {
    var alerts: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 12, weight: .bold))
                Text("Important care information").font(.rounded(size: 13, weight: .heavy))
            }
            .foregroundStyle(PS.danger)
            ForEach(alerts, id: \.self) { alert in
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Circle().fill(PS.danger).frame(width: 4.5, height: 4.5).offset(y: -2)
                    Text(alert).font(.rounded(size: 11.5, weight: .semibold)).foregroundStyle(PS.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(14)
        .frame(width: PS.contentWidth, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(PS.danger.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(PS.danger.opacity(0.25), lineWidth: 1))
    }
}

struct PassportScheduleBlock: View {
    var entries: [TimelineEntry]
    var showHeader: Bool
    var startIndex: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showHeader {
                PassportSectionHeader(title: String(localized: "Daily schedule"), symbol: "clock.fill", color: EditorSection.routine.color)
            } else {
                PassportSectionHeader(title: String(localized: "Daily schedule (continued)"), symbol: "clock.fill", color: EditorSection.routine.color)
            }
            VStack(spacing: 2) {
                ForEach(Array(entries.enumerated()), id: \.element.id) { offset, entry in
                    HStack(alignment: .top, spacing: 10) {
                        Text(entry.time.formatted)
                            .font(.rounded(size: 11.5, weight: .heavy))
                            .monospacedDigit()
                            .foregroundStyle(PS.ink)
                            .frame(width: 64, alignment: .trailing)
                        Image(systemName: entry.symbol)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 17, height: 17)
                            .background(Circle().fill(entry.color))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(entry.title).font(.rounded(size: 11.5, weight: .bold)).foregroundStyle(PS.ink)
                            if !entry.detail.isEmpty {
                                Text(entry.detail).font(.rounded(size: 10, weight: .medium)).foregroundStyle(PS.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 3).strokeBorder(PS.tertiary, lineWidth: 1)
                            .frame(width: 11, height: 11)
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill((startIndex + offset).isMultiple(of: 2) ? PS.sunken : .clear)
                    )
                }
            }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }
}

struct PassportFeedingBlock: View {
    var feeding: Feeding
    var includePhotos: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PassportSectionHeader(title: String(localized: "Feeding"), symbol: "fork.knife", color: EditorSection.feeding.color)
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 9) {
                    PassportField(label: String(localized: "Food"), value: feeding.foodBrand)
                    PassportField(label: String(localized: "Portions"), value: feeding.portionNotes)
                    if !feeding.meals.isEmpty {
                        PassportField(label: String(localized: "Meals"), value: feeding.meals.sorted { $0.time < $1.time }
                            .map { meal in [String(localized: "\(meal.label) at \(meal.time.formatted)"), meal.amount].filter { !$0.isEmpty }.joined(separator: " — ") }
                            .joined(separator: "\n"))
                    }
                    PassportField(label: String(localized: "Treats"), value: feeding.treats)
                    PassportField(label: String(localized: "Never feed"), value: feeding.forbiddenFoods, valueColor: PS.danger)
                }
                if includePhotos, let image = PhotoStore.image(named: feeding.foodPhotoFileName) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }
}

struct PassportMedicationBlock: View {
    var medication: Medication
    var showHeader: Bool
    var includePhotos: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if showHeader {
                PassportSectionHeader(title: String(localized: "Medication"), symbol: "pills.fill", color: EditorSection.medication.color)
            }
            HStack(alignment: .top, spacing: 14) {
                if includePhotos, let image = PhotoStore.image(named: medication.photoFileName) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: 74, height: 74)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(medication.name.isEmpty ? String(localized: "Medication") : medication.name)
                            .font(.rounded(size: 14, weight: .heavy)).foregroundStyle(PS.ink)
                        if !medication.dosage.isEmpty {
                            Text(medication.dosage).font(.rounded(size: 11.5, weight: .semibold)).foregroundStyle(PS.secondary)
                        }
                    }
                    HStack(spacing: 5) {
                        ForEach(medication.times.sorted(), id: \.self) { time in
                            Text(time.formatted)
                                .font(.rounded(size: 10, weight: .bold))
                                .foregroundStyle(EditorSection.medication.color)
                                .padding(.horizontal, 7).padding(.vertical, 3)
                                .background(Capsule().fill(EditorSection.medication.color.opacity(0.1)))
                        }
                        if medication.withFood {
                            Text("With food")
                                .font(.rounded(size: 10, weight: .bold))
                                .foregroundStyle(EditorSection.feeding.color)
                                .padding(.horizontal, 7).padding(.vertical, 3)
                                .background(Capsule().fill(EditorSection.feeding.color.opacity(0.12)))
                        }
                    }
                    if !medication.instructions.isEmpty {
                        Text(medication.instructions).font(.rounded(size: 11, weight: .medium)).foregroundStyle(PS.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(PS.sunken))
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }
}

struct PassportHealthBlock: View {
    var health: Health

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PassportSectionHeader(title: String(localized: "Health"), symbol: "heart.text.clipboard.fill", color: EditorSection.health.color)
            Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 9) {
                GridRow {
                    PassportField(label: String(localized: "Allergies"), value: health.allergies.isEmpty ? String(localized: "None known") : health.allergies)
                    PassportField(label: String(localized: "Medical conditions"), value: health.conditions.isEmpty ? String(localized: "None") : health.conditions)
                }
                if !health.restrictions.isEmpty || !health.specialCare.isEmpty {
                    GridRow {
                        PassportField(label: String(localized: "Restrictions"), value: health.restrictions)
                        PassportField(label: String(localized: "Special care"), value: health.specialCare)
                    }
                }
            }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }
}

struct PassportBehaviorBlock: View {
    var behavior: Behavior

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PassportSectionHeader(title: String(localized: "Personality & behavior"), symbol: "face.smiling.inverse", color: EditorSection.behavior.color)
            Grid(alignment: .topLeading, horizontalSpacing: 16, verticalSpacing: 9) {
                GridRow {
                    PassportField(label: String(localized: "Personality"), value: behavior.personality)
                    PassportField(label: String(localized: "Fears"), value: behavior.fears)
                }
                GridRow {
                    PassportField(label: String(localized: "Favorite things"), value: behavior.favoriteThings)
                    PassportField(label: String(localized: "Commands"), value: behavior.commands)
                }
            }
            HStack(spacing: 8) {
                compat(String(localized: "Children"), behavior.goodWithKids)
                compat(String(localized: "Dogs"), behavior.goodWithDogs)
                compat(String(localized: "Cats"), behavior.goodWithCats)
            }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }

    private func compat(_ label: String, _ value: Compatibility) -> some View {
        HStack(spacing: 6) {
            Image(systemName: value.symbol)
                .font(.system(size: 7, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 14, height: 14)
                .background(Circle().fill(value.color))
            HStack(spacing: 0) {
                Text("\(label): ").font(.rounded(size: 10.5, weight: .bold)).foregroundStyle(PS.ink)
                Text(value.label).font(.rounded(size: 10.5, weight: .medium)).foregroundStyle(PS.secondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(PS.sunken))
    }
}

struct PassportContactsBlock: View {
    var contacts: [EmergencyContact]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PassportSectionHeader(title: String(localized: "Emergency contacts"), symbol: "phone.fill", color: EditorSection.contacts.color)
            Grid(alignment: .topLeading, horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach(Array(stride(from: 0, to: contacts.count, by: 2)), id: \.self) { index in
                    GridRow {
                        card(contacts[index])
                        if index + 1 < contacts.count {
                            card(contacts[index + 1])
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }

    private func card(_ contact: EmergencyContact) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: contact.role.symbol)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(contact.role.color)
                .frame(width: 26, height: 26)
                .background(Circle().fill(contact.role.color.opacity(0.12)))
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.role.label.uppercased()).font(.rounded(size: 7.5, weight: .heavy)).tracking(0.8).foregroundStyle(contact.role.color)
                Text(contact.name.isEmpty ? "—" : contact.name).font(.rounded(size: 11.5, weight: .bold)).foregroundStyle(PS.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if !contact.phone.isEmpty {
                    Text(contact.phone).font(.rounded(size: 12, weight: .heavy)).foregroundStyle(PS.ink)
                }
                ForEach([contact.email, contact.address, contact.notes].filter { !$0.isEmpty }, id: \.self) { line in
                    Text(line).font(.rounded(size: 9.5, weight: .medium)).foregroundStyle(PS.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(PS.hairline, lineWidth: 1))
    }
}

struct PassportTextBlock: View {
    var title: String
    var symbol: String
    var color: Color
    var text: String
    var highlighted: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            PassportSectionHeader(title: title, symbol: symbol, color: color)
            Text(text)
                .font(.rounded(size: 11.5, weight: .medium))
                .foregroundStyle(PS.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(highlighted ? 12 : 0)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    if highlighted {
                        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(color.opacity(0.1))
                    }
                }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }
}

struct PassportGalleryBlock: View {
    var photos: [PetPhoto]
    var showHeader: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if showHeader {
                PassportSectionHeader(title: String(localized: "Photos"), symbol: "photo.on.rectangle.angled", color: EditorSection.gallery.color)
            }
            HStack(alignment: .top, spacing: 12) {
                ForEach(photos) { photo in
                    VStack(alignment: .leading, spacing: 4) {
                        if let image = PhotoStore.image(named: photo.fileName) {
                            Image(uiImage: image).resizable().scaledToFill()
                                .frame(width: 172, height: 132)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        if !photo.caption.isEmpty {
                            Text(photo.caption).font(.rounded(size: 10, weight: .semibold)).foregroundStyle(PS.secondary)
                                .frame(width: 172, alignment: .leading)
                        }
                    }
                }
            }
        }
        .frame(width: PS.contentWidth, alignment: .leading)
    }
}

// MARK: - Session cover

struct SessionCoverPage: View {
    var session: SittingSession
    var pets: [Pet]
    var owner: EmergencyContact?
    var options: ShareOptions
    var generatedAt: Date
    var pageCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            ZStack(alignment: .bottomLeading) {
                Palette.brandGradient
                Circle().fill(.white.opacity(0.12)).frame(width: 260).offset(x: 380, y: -120)
                Circle().fill(.white.opacity(0.10)).frame(width: 160).offset(x: 300, y: 40)
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 120, weight: .bold))
                    .foregroundStyle(.white.opacity(0.14))
                    .rotationEffect(.degrees(-18))
                    .offset(x: 400, y: -30)
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 7) {
                        BrandMark(size: 20).overlay(Circle().strokeBorder(.white, lineWidth: 1.5))
                        Text("PETSITTER · CARE PACKAGE").font(.rounded(size: 10, weight: .heavy)).tracking(2)
                    }
                    Text(session.displayTitle).font(.rounded(size: 36, weight: .heavy))
                    Text(session.dateRangeText + (session.nights > 0 ? " · " + String(localized: "\(session.nights) nights") : ""))
                        .font(.rounded(size: 15, weight: .semibold))
                    if !session.sitterName.isEmpty {
                        Text("Prepared for \(session.sitterName)").font(.rounded(size: 13, weight: .medium)).opacity(0.9)
                    }
                }
                .foregroundStyle(.white)
                .padding(26)
            }
            .frame(width: PS.contentWidth, height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            Text("Thank you for looking after \(pets.map(\.displayName).formatted(.list(type: .and)))! Everything you need is in this document: one section per pet, with their schedule, meals, medication and who to call.")
                .font(.rounded(size: 12.5, weight: .medium))
                .foregroundStyle(PS.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 10) {
                PassportSectionHeader(title: String(localized: "Who you're looking after"), symbol: "pawprint.fill", color: Palette.ember)
                ForEach(pets) { pet in
                    HStack(spacing: 12) {
                        PetArtwork(fileName: options.includePhotos ? pet.photoFileName : nil, theme: pet.theme, species: pet.species, glyphScale: 0.5)
                            .frame(width: 46, height: 46)
                            .clipShape(Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text(pet.displayName).font(.rounded(size: 14, weight: .heavy)).foregroundStyle(PS.ink)
                            Text(pet.subtitle).font(.rounded(size: 10.5, weight: .medium)).foregroundStyle(PS.secondary)
                        }
                        Spacer()
                        if !pet.medications.isEmpty {
                            tag(String(localized: "\(pet.medications.count) medications"), EditorSection.medication.color)
                        }
                        if !pet.health.allergies.isEmpty {
                            tag(String(localized: "Allergy"), PS.danger)
                        }
                        tag(String(localized: "\(pet.timeline.count) daily tasks"), EditorSection.routine.color)
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(PS.sunken))
                }
            }

            if !session.notes.isEmpty {
                PassportTextBlock(title: String(localized: "Notes for this stay"), symbol: "star.fill", color: Color(hex: 0xF5A524), text: session.notes, highlighted: true)
            }

            if let owner, !owner.name.isEmpty || !owner.phone.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Palette.success))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Reach the owner anytime").font(.rounded(size: 9, weight: .heavy)).tracking(0.6).foregroundStyle(PS.tertiary)
                        Text([owner.name, owner.phone].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.rounded(size: 14, weight: .heavy)).foregroundStyle(PS.ink)
                    }
                }
            }

            Spacer(minLength: 0)

            HStack {
                Text("Generated \(generatedAt.formatted(date: .long, time: .shortened)) · This is a snapshot — ask the owner for any updates.")
                Spacer()
                Text("1 / \(pageCount)")
            }
            .font(.rounded(size: 8.5, weight: .medium))
            .foregroundStyle(PS.tertiary)
        }
        .padding(PS.margin)
        .frame(width: PS.pageSize.width, height: PS.pageSize.height, alignment: .topLeading)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    private func tag(_ text: String, _ color: Color) -> some View {
        Text(text)
            .font(.rounded(size: 9.5, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.12)))
    }
}

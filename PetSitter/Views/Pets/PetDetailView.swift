import SwiftUI

enum EditorSection: String, Identifiable, CaseIterable {
    case basics, feeding, medication, routine, health, behavior, contacts, instructions, gallery
    var id: String { rawValue }

    var title: String {
        switch self {
        case .basics: String(localized: "Profile")
        case .feeding: String(localized: "Feeding")
        case .medication: String(localized: "Medication")
        case .routine: String(localized: "Daily Routine")
        case .health: String(localized: "Health")
        case .behavior: String(localized: "Personality & Behavior")
        case .contacts: String(localized: "Emergency Contacts")
        case .instructions: String(localized: "Special Instructions")
        case .gallery: String(localized: "Photos")
        }
    }

    var symbol: String {
        switch self {
        case .basics: "pawprint.fill"
        case .feeding: "fork.knife"
        case .medication: "pills.fill"
        case .routine: "clock.fill"
        case .health: "heart.text.clipboard.fill"
        case .behavior: "face.smiling.inverse"
        case .contacts: "phone.fill"
        case .instructions: "note.text"
        case .gallery: "photo.on.rectangle.angled"
        }
    }

    var color: Color {
        switch self {
        case .basics: Palette.ember
        case .feeding: Color(hex: 0xFF8A3D)
        case .medication: Color(hex: 0xE5484D)
        case .routine: Color(hex: 0x3D8BFF)
        case .health: Color(hex: 0xEC4899)
        case .behavior: Color(hex: 0x8B5CF6)
        case .contacts: Color(hex: 0x2FB67C)
        case .instructions: Color(hex: 0xF5A524)
        case .gallery: Color(hex: 0x06B6D4)
        }
    }
}

struct PetDetailView: View {
    let petID: UUID
    @Environment(PetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var editing: EditorSection?
    @State private var showShare = false
    @State private var confirmDelete = false

    private let heroHeight: CGFloat = 420

    var body: some View {
        if let pet = store.pet(id: petID) {
            content(pet)
        } else {
            ContentUnavailableView("Pet not found", systemImage: "pawprint")
        }
    }

    private func content(_ pet: Pet) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                hero(pet)
                VStack(spacing: 18) {
                    factsRow(pet)
                    if !pet.alerts.isEmpty { alertsCard(pet) }
                    scheduleCard(pet)
                    feedingCard(pet)
                    medicationCard(pet)
                    healthCard(pet)
                    behaviorCard(pet)
                    contactsCard(pet)
                    instructionsCard(pet)
                    galleryCard(pet)
                    Text("Last updated \(pet.updatedAt.formatted(.relative(presentation: .named)))")
                        .font(.rounded(.caption))
                        .foregroundStyle(Palette.inkTertiary)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 18)
                .padding(.top, -34)
                .padding(.bottom, 110)
                .readableWidth()
            }
        }
        .background(Palette.canvas)
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Edit profile", systemImage: "pencil") { editing = .basics }
                    Button("Share care passport", systemImage: "square.and.arrow.up") { showShare = true }
                    Divider()
                    Button("Delete \(pet.displayName)", systemImage: "trash", role: .destructive) { confirmDelete = true }
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button { showShare = true } label: {
                Label("Share Care Passport", systemImage: "paperplane.fill")
            }
            .buttonStyle(PrimaryCapsuleStyle(gradient: pet.theme.gradient))
            .frame(maxWidth: 520)
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
        .sheet(item: $editing) { section in
            PetEditorSheet(pet: pet, section: section, isNew: false)
        }
        .sheet(isPresented: $showShare) {
            ShareComposerView(initialPetIDs: [pet.id])
        }
        .confirmationDialog("Delete \(pet.displayName)?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                dismiss()
                Task {
                    try? await Task.sleep(for: .milliseconds(350))
                    store.delete(pet)
                }
            }
        } message: {
            Text("Their profile and photos will be removed from this iPhone.")
        }
    }

    // MARK: Hero

    private func hero(_ pet: Pet) -> some View {
        GeometryReader { geo in
            let minY = geo.frame(in: .scrollView).minY
            let stretch = max(0, minY)
            ZStack(alignment: .bottomLeading) {
                PetArtwork(fileName: pet.photoFileName, theme: pet.theme, species: pet.species, glyphScale: 0.34, glyphOffset: CGPoint(x: 0.2, y: 0.02))
                    .frame(width: geo.size.width, height: heroHeight + stretch)
                LinearGradient(colors: [.black.opacity(0.22), .clear, .clear, .black.opacity(0.45)],
                               startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 6) {
                    Text(pet.displayName)
                        .font(.rounded(size: 46, weight: .heavy))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.25), radius: 8, y: 3)
                    Text(pet.subtitle)
                        .font(.rounded(.title3, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 58)
                .frame(maxWidth: 700, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .frame(width: geo.size.width, height: heroHeight + stretch)
            .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 40, bottomTrailingRadius: 40, style: .continuous))
            .shadow(color: pet.theme.primary.opacity(0.25), radius: 20, y: 10)
            .offset(y: -stretch)
            .onTapGesture { editing = .basics }
        }
        .frame(height: heroHeight)
    }

    // MARK: Facts

    private func factsRow(_ pet: Pet) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                fact(pet.species.label, String(localized: "Species"), pet.species.symbol, pet.theme.primary)
                if let age = pet.shortAge { fact(age, String(localized: "Age"), "birthday.cake.fill", Color(hex: 0xEC4899)) }
                if let weight = pet.weightText { fact(weight, String(localized: "Weight"), "scalemass.fill", Palette.sky) }
                if pet.sex != .unknown { fact(pet.sex.label, String(localized: "Sex"), pet.sex.symbol, Palette.violet) }
                if !pet.microchip.isEmpty { fact(String(localized: "Chipped"), String(localized: "Microchip"), "wave.3.right", Palette.success) }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 6)
        }
        .scrollClipDisabled()
    }

    private func fact(_ value: String, _ label: String, _ symbol: String, _ color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 32, height: 32)
                .background(Circle().fill(color.opacity(0.14)))
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(.rounded(.subheadline, weight: .bold)).foregroundStyle(Palette.ink)
                Text(label).font(.rounded(.caption2, weight: .medium)).foregroundStyle(Palette.inkSecondary)
            }
        }
        .padding(.leading, 8)
        .padding(.trailing, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(Palette.surface).shadow(color: .black.opacity(0.06), radius: 10, y: 4))
    }

    // MARK: Alerts

    private func alertsCard(_ pet: Pet) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Palette.danger)
                Text("Good to know")
                    .font(.rounded(.headline, weight: .bold))
                    .foregroundStyle(Palette.ink)
            }
            ForEach(pet.alerts, id: \.self) { alert in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Circle().fill(Palette.danger).frame(width: 6, height: 6).offset(y: -2)
                    Text(alert)
                        .font(.rounded(.subheadline, weight: .medium))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Palette.danger.opacity(0.09))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Palette.danger.opacity(0.22), lineWidth: 1)
        )
    }

    // MARK: Schedule

    private func scheduleCard(_ pet: Pet) -> some View {
        let entries = pet.timeline
        return Group {
            if entries.isEmpty {
                EmptySectionButton(title: String(localized: "Build the daily routine"), symbol: "clock.fill", color: EditorSection.routine.color) {
                    editing = .routine
                }
            } else {
                DetailCard(section: .routine, title: String(localized: "Daily Schedule"), onEdit: { editing = .routine }) {
                    VStack(spacing: 0) {
                        ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                            TimelineRow(entry: entry, isFirst: index == 0, isLast: index == entries.count - 1)
                        }
                    }
                }
            }
        }
    }

    // MARK: Sections

    @ViewBuilder
    private func feedingCard(_ pet: Pet) -> some View {
        if pet.feeding.isEmpty {
            EmptySectionButton(title: String(localized: "Add feeding info"), symbol: "fork.knife", color: EditorSection.feeding.color) { editing = .feeding }
        } else {
            DetailCard(section: .feeding, onEdit: { editing = .feeding }) {
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 14) {
                        LabeledText(label: String(localized: "Food"), value: pet.feeding.foodBrand)
                        LabeledText(label: String(localized: "Portions"), value: pet.feeding.portionNotes)
                    }
                    if let image = PhotoStore.image(named: pet.feeding.foodPhotoFileName) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 84, height: 84)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
                if !pet.feeding.meals.isEmpty {
                    FlowRow(spacing: 8) {
                        ForEach(pet.feeding.meals.sorted { $0.time < $1.time }) { meal in
                            Pill(text: [meal.label, meal.time.formatted, meal.amount].filter { !$0.isEmpty }.joined(separator: " · "),
                                 symbol: "clock.fill", tint: EditorSection.feeding.color)
                        }
                    }
                }
                LabeledText(label: String(localized: "Treats"), value: pet.feeding.treats)
                if !pet.feeding.forbiddenFoods.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "nosign").foregroundStyle(Palette.danger).font(.system(size: 16, weight: .bold))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("NEVER FEED").font(.rounded(.caption2, weight: .bold)).tracking(0.8).foregroundStyle(Palette.danger)
                            Text(pet.feeding.forbiddenFoods).font(.rounded(.body, weight: .medium)).foregroundStyle(Palette.ink)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Palette.danger.opacity(0.08)))
                }
            }
        }
    }

    @ViewBuilder
    private func medicationCard(_ pet: Pet) -> some View {
        if pet.medications.isEmpty {
            EmptySectionButton(title: String(localized: "Add medication"), symbol: "pills.fill", color: EditorSection.medication.color) { editing = .medication }
        } else {
            DetailCard(section: .medication, onEdit: { editing = .medication }) {
                ForEach(pet.medications) { med in
                    HStack(alignment: .top, spacing: 14) {
                        if let image = PhotoStore.image(named: med.photoFileName) {
                            Image(uiImage: image).resizable().scaledToFill()
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(med.name.isEmpty ? String(localized: "Medication") : med.name)
                                .font(.rounded(.headline, weight: .bold))
                                .foregroundStyle(Palette.ink)
                            if !med.dosage.isEmpty {
                                Text(med.dosage).font(.rounded(.subheadline, weight: .medium)).foregroundStyle(Palette.inkSecondary)
                            }
                            FlowRow(spacing: 6) {
                                ForEach(med.times.sorted(), id: \.self) { time in
                                    Pill(text: time.formatted, symbol: "clock.fill", tint: EditorSection.medication.color)
                                }
                                if med.withFood {
                                    Pill(text: String(localized: "With food"), symbol: "fork.knife", tint: EditorSection.feeding.color)
                                }
                            }
                            if !med.instructions.isEmpty {
                                Text(med.instructions).font(.rounded(.subheadline)).foregroundStyle(Palette.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    if med.id != pet.medications.last?.id { Divider().overlay(Palette.hairline) }
                }
            }
        }
    }

    @ViewBuilder
    private func healthCard(_ pet: Pet) -> some View {
        if pet.health.isEmpty {
            EmptySectionButton(title: String(localized: "Add health information"), symbol: "heart.text.clipboard.fill", color: EditorSection.health.color) { editing = .health }
        } else {
            DetailCard(section: .health, onEdit: { editing = .health }) {
                LabeledText(label: String(localized: "Allergies"), value: pet.health.allergies, symbol: "allergens")
                LabeledText(label: String(localized: "Medical conditions"), value: pet.health.conditions, symbol: "cross.case.fill")
                LabeledText(label: String(localized: "Restrictions"), value: pet.health.restrictions, symbol: "hand.raised.fill")
                LabeledText(label: String(localized: "Special care"), value: pet.health.specialCare, symbol: "sparkles")
            }
        }
    }

    @ViewBuilder
    private func behaviorCard(_ pet: Pet) -> some View {
        if pet.behavior.isEmpty {
            EmptySectionButton(title: String(localized: "Describe their personality"), symbol: "face.smiling.inverse", color: EditorSection.behavior.color) { editing = .behavior }
        } else {
            DetailCard(section: .behavior, onEdit: { editing = .behavior }) {
                LabeledText(label: String(localized: "Personality"), value: pet.behavior.personality)
                LabeledText(label: String(localized: "Fears"), value: pet.behavior.fears)
                LabeledText(label: String(localized: "Favorite things"), value: pet.behavior.favoriteThings)
                LabeledText(label: String(localized: "Commands"), value: pet.behavior.commands)
                HStack(spacing: 8) {
                    compat(String(localized: "Kids"), "figure.and.child.holdinghands", pet.behavior.goodWithKids)
                    compat(String(localized: "Dogs"), "dog.fill", pet.behavior.goodWithDogs)
                    compat(String(localized: "Cats"), "cat.fill", pet.behavior.goodWithCats)
                }
            }
        }
    }

    private func compat(_ label: String, _ symbol: String, _ value: Compatibility) -> some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                Image(systemName: symbol)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Palette.surfaceSunken))
                Image(systemName: value.symbol)
                    .font(.system(size: 9, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 18, height: 18)
                    .background(Circle().fill(value.color))
                    .overlay(Circle().strokeBorder(Palette.surface, lineWidth: 2))
            }
            Text(label).font(.rounded(.caption, weight: .bold)).foregroundStyle(Palette.ink)
            Text(value.label).font(.rounded(.caption2, weight: .medium)).foregroundStyle(value.color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.surfaceSunken.opacity(0.5)))
    }

    @ViewBuilder
    private func contactsCard(_ pet: Pet) -> some View {
        let contacts = store.contacts(for: pet)
        if contacts.isEmpty {
            EmptySectionButton(title: String(localized: "Add emergency contacts"), symbol: "phone.fill", color: EditorSection.contacts.color) { editing = .contacts }
        } else {
            DetailCard(section: .contacts, onEdit: { editing = .contacts }) {
                ForEach(contacts) { contact in
                    ContactRow(contact: contact)
                }
            }
        }
    }

    @ViewBuilder
    private func instructionsCard(_ pet: Pet) -> some View {
        if pet.instructions.isEmpty {
            EmptySectionButton(title: String(localized: "Add special instructions"), symbol: "note.text", color: EditorSection.instructions.color) { editing = .instructions }
        } else {
            DetailCard(section: .instructions, onEdit: { editing = .instructions }) {
                Text(pet.instructions)
                    .font(.rounded(.body))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func galleryCard(_ pet: Pet) -> some View {
        if pet.gallery.isEmpty {
            EmptySectionButton(title: String(localized: "Add photos (food, toys, harness…)"), symbol: "photo.on.rectangle.angled", color: EditorSection.gallery.color) { editing = .gallery }
        } else {
            DetailCard(section: .gallery, onEdit: { editing = .gallery }) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(pet.gallery) { photo in
                            VStack(alignment: .leading, spacing: 6) {
                                if let image = PhotoStore.image(named: photo.fileName) {
                                    Image(uiImage: image).resizable().scaledToFill()
                                        .frame(width: 130, height: 130)
                                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                }
                                if !photo.caption.isEmpty {
                                    Text(photo.caption).font(.rounded(.caption, weight: .medium)).foregroundStyle(Palette.inkSecondary)
                                        .lineLimit(1).frame(width: 130, alignment: .leading)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Reusable detail pieces

struct DetailCard<Content: View>: View {
    var section: EditorSection
    var title: String? = nil
    var onEdit: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                IconBadge(symbol: section.symbol, color: section.color, size: 34)
                Text(title ?? section.title)
                    .font(.rounded(.headline, weight: .bold))
                    .foregroundStyle(Palette.ink)
                Spacer()
                Button(action: onEdit) {
                    Text("Edit")
                        .font(.rounded(.subheadline, weight: .semibold))
                        .foregroundStyle(section.color)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(section.color.opacity(0.12)))
                }
                .buttonStyle(.plain)
            }
            content
        }
        .card()
    }
}

struct TimelineRow: View {
    var entry: TimelineEntry
    var isFirst: Bool
    var isLast: Bool
    var isDone: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(entry.time.formatted)
                .font(.rounded(.subheadline, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .frame(width: 74, alignment: .trailing)
                .padding(.top, 8)

            VStack(spacing: 0) {
                Rectangle().fill(isFirst ? .clear : Palette.hairline).frame(width: 2, height: 8)
                Image(systemName: entry.symbol)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(entry.color))
                Rectangle().fill(isLast ? .clear : Palette.hairline).frame(width: 2).frame(maxHeight: .infinity)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title)
                    .font(.rounded(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if !entry.detail.isEmpty {
                    Text(entry.detail)
                        .font(.rounded(.caption))
                        .foregroundStyle(Palette.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 9)
            .padding(.bottom, 12)
            Spacer(minLength: 0)
        }
    }
}

struct ContactRow: View {
    var contact: EmergencyContact

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: contact.role.symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(contact.role.color)
                .frame(width: 42, height: 42)
                .background(Circle().fill(contact.role.color.opacity(0.13)))
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.role.label.uppercased())
                    .font(.rounded(.caption2, weight: .bold)).tracking(0.6)
                    .foregroundStyle(contact.role.color)
                Text(contact.name.isEmpty ? "—" : contact.name)
                    .font(.rounded(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if !contact.phone.isEmpty {
                    Text(contact.phone).font(.rounded(.caption)).foregroundStyle(Palette.inkSecondary)
                }
            }
            Spacer()
            if !contact.phone.isEmpty, let url = URL(string: "tel:\(contact.phone.filter { $0.isNumber || $0 == "+" })") {
                Link(destination: url) {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Palette.success))
                }
            }
        }
    }
}

/// Simple wrapping layout for pills.
struct FlowRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, width: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            width = max(width, x - spacing)
        }
        return CGSize(width: min(width, maxWidth), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

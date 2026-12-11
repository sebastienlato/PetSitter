import SwiftUI

struct PetsListView: View {
    @Environment(PetStore.self) private var store
    @State private var newPet: Pet?
    @State private var showShare = false
    @State private var petToDelete: Pet?

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.pets.isEmpty {
                    EmptyPetsView(addPet: addPet, loadSamples: { withAnimation(.spring) { store.loadSamples() } })
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .readableWidth(560)
                } else {
                    VStack(alignment: .leading, spacing: 18) {
                        Text(greeting)
                            .font(.rounded(.subheadline, weight: .medium))
                            .foregroundStyle(Palette.inkSecondary)
                            .padding(.top, -6)

                        if let next = nextUp {
                            NextUpCard(entry: next.entry, pet: next.pet)
                        }

                        // One column on iPhone, two or more on iPad.
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 330), spacing: 18)], spacing: 18) {
                            ForEach(store.pets) { pet in
                                NavigationLink(value: pet.id) {
                                    PetCard(pet: pet)
                                }
                                .buttonStyle(PressableStyle())
                                .contextMenu {
                                    Button("Delete \(pet.displayName)", systemImage: "trash", role: .destructive) {
                                        petToDelete = pet
                                    }
                                }
                            }
                        }

                        Button(action: addPet) {
                            Label("Add another pet", systemImage: "plus")
                                .font(.rounded(.headline, weight: .semibold))
                                .foregroundStyle(Palette.ember)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(
                                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [7, 6]))
                                        .foregroundStyle(Palette.ember.opacity(0.45))
                                )
                        }
                        .buttonStyle(PressableStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                    .readableWidth(1040)
                }
            }
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle("My Pets")
            .toolbar {
                if !store.pets.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Share", systemImage: "square.and.arrow.up") { showShare = true }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add pet", systemImage: "plus", action: addPet)
                }
            }
            .navigationDestination(for: UUID.self) { id in
                PetDetailView(petID: id)
            }
            .sheet(item: $newPet) { pet in
                PetEditorSheet(pet: pet, section: .basics, isNew: true)
            }
            .sheet(isPresented: $showShare) {
                ShareComposerView(initialPetIDs: store.pets.map(\.id))
            }
            .confirmationDialog(
                "Delete \(petToDelete?.displayName ?? "")?",
                isPresented: Binding(get: { petToDelete != nil }, set: { if !$0 { petToDelete = nil } }),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let pet = petToDelete { withAnimation { store.delete(pet) } }
                }
            } message: {
                Text("Their profile and photos will be removed from this iPhone.")
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        let part = hour < 12 ? String(localized: "Good morning") : hour < 18 ? String(localized: "Good afternoon") : String(localized: "Good evening")
        let count = store.pets.count
        return String(localized: "\(part) · your little family of \(count)")
    }

    private var nextUp: (entry: TimelineEntry, pet: Pet)? {
        let now = TimeOfDay.now
        let upcoming = store.pets.flatMap { pet in pet.timeline.map { (entry: $0, pet: pet) } }
            .filter { $0.entry.time >= now && !store.isDone($0.entry) }
            .sorted { $0.entry.time < $1.entry.time }
        return upcoming.first
    }

    private func addPet() {
        var pet = Pet()
        let used = Set(store.pets.map(\.theme))
        pet.theme = PetTheme.allCases.first { !used.contains($0) } ?? PetTheme.allCases.randomElement() ?? .sunset
        newPet = pet
    }
}

// MARK: - Pet card

struct PetCard: View {
    var pet: Pet

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PetArtwork(fileName: pet.photoFileName, theme: pet.theme, species: pet.species, glyphScale: 0.42, glyphOffset: CGPoint(x: 0.3, y: -0.04))

            LinearGradient(
                colors: [.clear, .black.opacity(pet.photoFileName == nil ? 0.18 : 0.6)],
                startPoint: .center, endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    if !pet.medications.isEmpty {
                        Pill(text: String(localized: "\(pet.medications.count) meds"), symbol: "pills.fill", style: .glass)
                    }
                    if !pet.health.allergies.isEmpty {
                        Pill(text: String(localized: "Allergy"), symbol: "exclamationmark.triangle.fill", tint: Palette.danger, style: .solid)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(.ultraThinMaterial).environment(\.colorScheme, .dark))
                }
                Spacer()
                Text(pet.displayName)
                    .font(.rounded(size: 34, weight: .heavy))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.2), radius: 6, y: 2)
                Text(pet.subtitle)
                    .font(.rounded(.subheadline, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                HStack(spacing: 6) {
                    let count = pet.timeline.count
                    if count > 0 {
                        Pill(text: String(localized: "\(count) daily tasks"), symbol: "clock.fill", style: .glass)
                    }
                    if let weight = pet.weightText {
                        Pill(text: weight, symbol: "scalemass.fill", style: .glass)
                    }
                }
                .padding(.top, 10)
            }
            .padding(18)
        }
        .frame(height: 250)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: pet.theme.primary.opacity(0.28), radius: 18, x: 0, y: 10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pet.displayName), \(pet.subtitle)")
        .accessibilityHint(Text("Opens the care profile of \(pet.displayName)"))
    }
}

// MARK: - Next up

struct NextUpCard: View {
    var entry: TimelineEntry
    var pet: Pet

    var body: some View {
        HStack(spacing: 14) {
            IconBadge(symbol: entry.symbol, color: entry.color, size: 46)
            VStack(alignment: .leading, spacing: 3) {
                Text("NEXT UP · \(relative)")
                    .font(.rounded(.caption2, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(entry.color)
                Text("\(entry.title) for \(pet.displayName)")
                    .font(.rounded(.headline, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Text([entry.time.formatted, entry.detail].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.rounded(.subheadline))
                    .foregroundStyle(Palette.inkSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            PetAvatar(pet: pet, size: 40)
        }
        .card(padding: 16, radius: 24)
    }

    private var relative: String {
        let minutes = entry.time.totalMinutes - TimeOfDay.now.totalMinutes
        if minutes <= 1 { return String(localized: "NOW") }
        if minutes < 60 { return String(localized: "IN \(minutes) MIN") }
        let h = minutes / 60, m = minutes % 60
        return m == 0 ? String(localized: "IN \(h)H") : String(localized: "IN \(h)H \(m)M")
    }
}

// MARK: - Empty state

struct EmptyPetsView: View {
    var addPet: () -> Void
    var loadSamples: () -> Void
    @State private var float = false

    var body: some View {
        VStack(spacing: 26) {
            ZStack {
                Circle()
                    .fill(Palette.brandGradient)
                    .frame(width: 210, height: 210)
                    .blur(radius: 50)
                    .opacity(0.45)
                ZStack {
                    floatingBubble(symbol: "cat.fill", theme: .lavender, size: 74)
                        .offset(x: -92, y: 46)
                    floatingBubble(symbol: "hare.fill", theme: .meadow, size: 62)
                        .offset(x: 96, y: 54)
                    floatingBubble(symbol: "dog.fill", theme: .sunset, size: 132)
                        .offset(y: float ? -8 : 8)
                }
            }
            .frame(height: 250)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { float = true }
            }

            VStack(spacing: 10) {
                Text("Everything they need\nto care for your pet")
                    .font(.rounded(size: 30, weight: .heavy))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Palette.ink)
                Text("Create a care profile once — photos, meals, medication, routine and contacts — then share a beautiful care passport with your sitter in one tap.")
                    .font(.rounded(.body))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Palette.inkSecondary)
            }

            VStack(spacing: 12) {
                Button(action: addPet) {
                    Label("Add your first pet", systemImage: "plus")
                }
                .buttonStyle(PrimaryCapsuleStyle())

                Button(action: loadSamples) {
                    Text("Explore with sample pets")
                        .font(.rounded(.subheadline, weight: .semibold))
                        .foregroundStyle(Palette.ember)
                        .padding(.vertical, 8)
                }
            }

            HStack(spacing: 18) {
                promise("lock.fill", String(localized: "Private"))
                promise("wifi.slash", String(localized: "Offline"))
                promise("person.crop.circle.badge.xmark", String(localized: "No account"))
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 20)
    }

    private func floatingBubble(symbol: String, theme: PetTheme, size: CGFloat) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(theme.gradient))
            .overlay(Circle().strokeBorder(.white.opacity(0.7), lineWidth: 3))
            .shadow(color: theme.primary.opacity(0.35), radius: 14, y: 8)
    }

    private func promise(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol).font(.system(size: 11, weight: .bold))
            Text(text).font(.rounded(.caption, weight: .semibold))
        }
        .foregroundStyle(Palette.inkTertiary)
    }
}

import SwiftUI

/// Edits a draft copy of a pet. Nothing is saved until the user taps Save.
struct PetEditorSheet: View {
    @Environment(PetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Pet
    @State private var newFiles: [String] = []
    let section: EditorSection
    let isNew: Bool

    init(pet: Pet, section: EditorSection, isNew: Bool) {
        _draft = State(initialValue: pet)
        self.section = section
        self.isNew = isNew
    }

    var body: some View {
        NavigationStack {
            Form {
                switch section {
                case .basics: BasicsForm(pet: $draft, track: track)
                case .feeding: FeedingForm(pet: $draft, track: track)
                case .medication: MedicationForm(pet: $draft, track: track)
                case .routine: RoutineForm(pet: $draft)
                case .health: HealthForm(pet: $draft)
                case .behavior: BehaviorForm(pet: $draft)
                case .contacts: ContactsForm(pet: $draft)
                case .instructions: InstructionsForm(pet: $draft)
                case .gallery: GalleryForm(pet: $draft, track: track)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.canvas)
            .tint(Palette.ember)
            .navigationTitle(isNew ? String(localized: "New Pet") : section.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { cancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") { save() }
                        .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .interactiveDismissDisabled(draft != store.pet(id: draft.id) && !isNewAndUntouched)
    }

    private var isNewAndUntouched: Bool { isNew && draft.name.isEmpty && draft.photoFileName == nil }

    private func track(_ file: String) { newFiles.append(file) }

    private func save() {
        draft.routine.sort { $0.time < $1.time }
        draft.feeding.meals.sort { $0.time < $1.time }
        for index in draft.medications.indices { draft.medications[index].times.sort() }
        draft.name = draft.name.trimmingCharacters(in: .whitespaces)
        store.upsert(draft)
        // Files that were added then replaced during this edit are no longer referenced.
        let used = Set(draft.allPhotoFileNames)
        newFiles.filter { !used.contains($0) }.forEach { PhotoStore.delete($0) }
        dismiss()
    }

    private func cancel() {
        newFiles.forEach { PhotoStore.delete($0) }
        dismiss()
    }
}

// MARK: - Helpers

func timeBinding(_ time: Binding<TimeOfDay>) -> Binding<Date> {
    Binding(get: { time.wrappedValue.date() }, set: { time.wrappedValue = TimeOfDay(date: $0) })
}

struct FormIconLabel: View {
    var title: String
    var symbol: String
    var color: Color

    var body: some View {
        Label {
            Text(title).font(.rounded(.body, weight: .semibold))
        } icon: {
            Image(systemName: symbol).foregroundStyle(color)
        }
    }
}

struct PhotoThumbRow: View {
    var title: String
    var fileName: String?
    var onPick: (UIImage) -> Void
    var onRemove: () -> Void
    @State private var picking = false

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let image = PhotoStore.image(named: fileName) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(Palette.inkTertiary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Palette.surfaceSunken)
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.rounded(.subheadline, weight: .semibold))
                Button(fileName == nil ? String(localized: "Add photo") : String(localized: "Replace photo")) { picking = true }
                    .font(.rounded(.subheadline, weight: .medium))
                    .buttonStyle(.borderless)
            }
            Spacer()
            if fileName != nil {
                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
            }
        }
        .photoSource(isPresented: $picking, onImage: onPick)
    }
}

// MARK: - Basics

struct BasicsForm: View {
    @Binding var pet: Pet
    var track: (String) -> Void
    @State private var picking = false

    var body: some View {
        Section {
            VStack(spacing: 14) {
                Button { picking = true } label: {
                    PetArtwork(fileName: pet.photoFileName, theme: pet.theme, species: pet.species, glyphScale: 0.42)
                        .frame(width: 136, height: 136)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(.white, lineWidth: 4))
                        .shadow(color: pet.theme.primary.opacity(0.35), radius: 16, y: 8)
                        .overlay(alignment: .bottomTrailing) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 40, height: 40)
                                .background(Circle().fill(Palette.brandGradient))
                                .overlay(Circle().strokeBorder(.white, lineWidth: 3))
                        }
                }
                .buttonStyle(PressableStyle())

                HStack(spacing: 16) {
                    Button(pet.photoFileName == nil ? String(localized: "Add photo") : String(localized: "Change photo")) { picking = true }
                    if pet.photoFileName != nil {
                        Button("Remove", role: .destructive) { pet.photoFileName = nil }
                    }
                }
                .font(.rounded(.subheadline, weight: .semibold))
                .buttonStyle(.borderless)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .listRowBackground(Color.clear)
            .photoSource(isPresented: $picking) { image in
                if let name = PhotoStore.save(image) {
                    track(name)
                    pet.photoFileName = name
                }
            }
        }

        Section("Identity") {
            TextField("Name", text: $pet.name)
                .font(.rounded(.title3, weight: .semibold))
            Picker("Species", selection: $pet.species) {
                ForEach(Species.allCases) { s in
                    Label(s.label, systemImage: s.symbol).tag(s)
                }
            }
            TextField("Breed", text: $pet.breed)
            Picker("Sex", selection: $pet.sex) {
                ForEach(Sex.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
        }

        Section("Details") {
            Toggle("Birthday known", isOn: Binding(
                get: { pet.birthday != nil },
                set: { pet.birthday = $0 ? (pet.birthday ?? Calendar.current.date(byAdding: .year, value: -1, to: .now)) : nil }
            ))
            if pet.birthday != nil {
                DatePicker("Birthday", selection: Binding(
                    get: { pet.birthday ?? .now },
                    set: { pet.birthday = $0 }
                ), in: ...Date.now, displayedComponents: .date)
            }
            HStack {
                Text("Weight")
                Spacer()
                TextField("0", value: $pet.weightKg, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 90)
                Text("kg").foregroundStyle(.secondary)
            }
            TextField("Microchip number", text: $pet.microchip)
                .keyboardType(.numbersAndPunctuation)
        }

        Section {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(PetTheme.allCases) { theme in
                        Button {
                            withAnimation(.spring(response: 0.3)) { pet.theme = theme }
                        } label: {
                            Circle()
                                .fill(theme.gradient)
                                .frame(width: 42, height: 42)
                                .overlay {
                                    if pet.theme == theme {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 15, weight: .heavy))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .overlay(Circle().strokeBorder(.white, lineWidth: pet.theme == theme ? 3 : 0))
                                .shadow(color: theme.primary.opacity(pet.theme == theme ? 0.5 : 0), radius: 8, y: 3)
                                .scaleEffect(pet.theme == theme ? 1.08 : 1)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
            }
        } header: {
            Text("Signature color")
        } footer: {
            Text("Used for this pet's cards and care passport.")
        }
    }
}

// MARK: - Feeding

struct FeedingForm: View {
    @Binding var pet: Pet
    var track: (String) -> Void

    var body: some View {
        Section("Food") {
            TextField("Brand & type (e.g. Royal Canin Adult)", text: $pet.feeding.foodBrand)
            TextField("Portion notes", text: $pet.feeding.portionNotes, axis: .vertical)
                .lineLimit(2...5)
            PhotoThumbRow(title: String(localized: "Food packaging"), fileName: pet.feeding.foodPhotoFileName) { image in
                if let name = PhotoStore.save(image) {
                    track(name)
                    pet.feeding.foodPhotoFileName = name
                }
            } onRemove: {
                pet.feeding.foodPhotoFileName = nil
            }
        }

        Section {
            ForEach($pet.feeding.meals) { $meal in
                VStack(spacing: 10) {
                    HStack {
                        TextField("Meal name", text: $meal.label)
                            .font(.rounded(.body, weight: .semibold))
                        DatePicker("Time", selection: timeBinding($meal.time), displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    TextField("Amount (e.g. 1 cup)", text: $meal.amount)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .onDelete { pet.feeding.meals.remove(atOffsets: $0) }

            Button {
                withAnimation {
                    let next = (pet.feeding.meals.map(\.time).max()?.hour ?? 6) + 5
                    pet.feeding.meals.append(Meal(time: TimeOfDay(hour: min(next, 21)), label: defaultMealName, amount: ""))
                }
            } label: {
                FormIconLabel(title: String(localized: "Add meal"), symbol: "plus.circle.fill", color: EditorSection.feeding.color)
            }
        } header: {
            Text("Meals")
        } footer: {
            Text("Meals appear automatically in the daily schedule.")
        }

        Section("Treats & restrictions") {
            TextField("Treats allowed", text: $pet.feeding.treats, axis: .vertical)
            TextField("Never feed (e.g. chicken, grapes)", text: $pet.feeding.forbiddenFoods, axis: .vertical)
        }
    }

    private var defaultMealName: String {
        switch pet.feeding.meals.count {
        case 0: String(localized: "Breakfast")
        case 1: String(localized: "Dinner")
        default: String(localized: "Meal")
        }
    }
}

// MARK: - Medication

struct MedicationForm: View {
    @Binding var pet: Pet
    var track: (String) -> Void

    var body: some View {
        ForEach($pet.medications) { $med in
            Section {
                TextField("Medication name", text: $med.name)
                    .font(.rounded(.body, weight: .semibold))
                TextField("Dosage (e.g. 16 mg · 1 tablet)", text: $med.dosage)

                ForEach(med.times.indices, id: \.self) { index in
                    HStack {
                        Label("Give at", systemImage: "clock")
                        Spacer()
                        DatePicker("Time", selection: timeBinding($med.times[index]), displayedComponents: .hourAndMinute)
                            .labelsHidden()
                        Button(role: .destructive) {
                            if med.times.indices.contains(index) { med.times.remove(at: index) }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        .buttonStyle(.borderless)
                    }
                }
                Button {
                    withAnimation {
                        var candidate = TimeOfDay(hour: med.times.last.map { min($0.hour + 12, 22) } ?? 8)
                        while med.times.contains(candidate) { candidate.minute += 15 }
                        med.times.append(candidate)
                    }
                } label: {
                    FormIconLabel(title: String(localized: "Add a time"), symbol: "plus.circle.fill", color: EditorSection.medication.color)
                }

                Toggle("Give with food", isOn: $med.withFood)
                TextField("How to give it (e.g. hide in cheese)", text: $med.instructions, axis: .vertical)
                    .lineLimit(2...5)
                PhotoThumbRow(title: String(localized: "Medication photo"), fileName: med.photoFileName) { image in
                    if let name = PhotoStore.save(image) {
                        track(name)
                        med.photoFileName = name
                    }
                } onRemove: {
                    med.photoFileName = nil
                }
                Button("Remove medication", role: .destructive) {
                    withAnimation { pet.medications.removeAll { $0.id == med.id } }
                }
            } header: {
                Text(med.name.isEmpty ? String(localized: "Medication") : med.name)
            }
        }

        Section {
            Button {
                withAnimation { pet.medications.append(Medication(times: [TimeOfDay(hour: 8)])) }
            } label: {
                FormIconLabel(title: String(localized: "Add medication"), symbol: "pills.fill", color: EditorSection.medication.color)
            }
        } footer: {
            Text("Each dose time is added to the daily schedule. Always follow your veterinarian's prescription.")
        }
    }
}

// MARK: - Routine

struct RoutineForm: View {
    @Binding var pet: Pet

    var body: some View {
        Section {
            ForEach($pet.routine) { $item in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        Menu {
                            Picker("Type", selection: $item.kind) {
                                ForEach(RoutineKind.allCases) { kind in
                                    Label(kind.label, systemImage: kind.symbol).tag(kind)
                                }
                            }
                        } label: {
                            IconBadge(symbol: item.kind.symbol, color: item.kind.color, size: 36)
                        }
                        TextField(item.kind.label, text: $item.title)
                            .font(.rounded(.body, weight: .semibold))
                        DatePicker("Time", selection: timeBinding($item.time), displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    TextField("Notes", text: $item.notes, axis: .vertical)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .onDelete { pet.routine.remove(atOffsets: $0) }
        } header: {
            Text("Activities")
        } footer: {
            Text("Tap an icon to change the activity type. Meals and medication are added to the schedule from their own sections.")
        }

        Section("Quick add") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(RoutineKind.allCases) { kind in
                        Button {
                            withAnimation { pet.routine.append(RoutineItem(time: suggestedTime(for: kind), kind: kind)) }
                        } label: {
                            VStack(spacing: 6) {
                                IconBadge(symbol: kind.symbol, color: kind.color, size: 42)
                                Text(kind.label).font(.rounded(.caption2, weight: .semibold)).foregroundStyle(Palette.ink)
                            }
                            .frame(width: 74)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }

    private func suggestedTime(for kind: RoutineKind) -> TimeOfDay {
        switch kind {
        case .wake: TimeOfDay(hour: 7)
        case .walk: TimeOfDay(hour: 12)
        case .potty: TimeOfDay(hour: 7)
        case .play: TimeOfDay(hour: 16)
        case .nap: TimeOfDay(hour: 14)
        case .grooming: TimeOfDay(hour: 19)
        case .bedtime: TimeOfDay(hour: 22)
        case .other: TimeOfDay(hour: 10)
        }
    }
}

// MARK: - Health / behavior / instructions

struct HealthForm: View {
    @Binding var pet: Pet

    var body: some View {
        Section {
            TextField("Allergies", text: $pet.health.allergies, axis: .vertical)
            TextField("Medical conditions", text: $pet.health.conditions, axis: .vertical)
            TextField("Physical restrictions", text: $pet.health.restrictions, axis: .vertical)
            TextField("Special care requirements", text: $pet.health.specialCare, axis: .vertical)
        } footer: {
            Text("Allergies and conditions are highlighted at the top of every care passport.")
        }
    }
}

struct BehaviorForm: View {
    @Binding var pet: Pet

    var body: some View {
        Section("Personality") {
            TextField("Personality", text: $pet.behavior.personality, axis: .vertical)
            TextField("Fears & anxieties", text: $pet.behavior.fears, axis: .vertical)
            TextField("Favorite toys & things", text: $pet.behavior.favoriteThings, axis: .vertical)
            TextField("Commands they know", text: $pet.behavior.commands, axis: .vertical)
        }
        Section("Gets along with") {
            compatPicker("Children", $pet.behavior.goodWithKids)
            compatPicker("Dogs", $pet.behavior.goodWithDogs)
            compatPicker("Cats", $pet.behavior.goodWithCats)
        }
    }

    private func compatPicker(_ title: String, _ value: Binding<Compatibility>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.rounded(.subheadline, weight: .semibold))
            Picker(title, selection: value) {
                ForEach(Compatibility.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.segmented)
        }
        .padding(.vertical, 4)
    }
}

struct InstructionsForm: View {
    @Binding var pet: Pet

    var body: some View {
        Section {
            TextField("Anything unique the sitter should know…", text: $pet.instructions, axis: .vertical)
                .lineLimit(8...20)
        } footer: {
            Text("House rules, hiding spots, door codes for the yard, how they like to be comforted…")
        }
    }
}

// MARK: - Contacts

struct ContactsForm: View {
    @Binding var pet: Pet
    @Environment(PetStore.self) private var store

    var body: some View {
        if !store.settings.ownerName.isEmpty, !pet.contacts.contains(where: { $0.role == .owner }) {
            Section {
                Label("Your owner profile (\(store.settings.ownerName)) is added automatically.", systemImage: "person.crop.circle.badge.checkmark")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }

        ForEach($pet.contacts) { $contact in
            Section {
                Picker("Role", selection: $contact.role) {
                    ForEach(ContactRole.allCases) { Label($0.label, systemImage: $0.symbol).tag($0) }
                }
                TextField("Name", text: $contact.name)
                    .textContentType(.name)
                TextField("Phone", text: $contact.phone)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                TextField("Email", text: $contact.email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                TextField("Address", text: $contact.address, axis: .vertical)
                TextField("Notes", text: $contact.notes, axis: .vertical)
                Button("Remove contact", role: .destructive) {
                    withAnimation { pet.contacts.removeAll { $0.id == contact.id } }
                }
            } header: {
                Text(contact.role.label)
            }
        }

        Section {
            Menu {
                ForEach(ContactRole.allCases) { role in
                    Button(role.label, systemImage: role.symbol) {
                        withAnimation { pet.contacts.append(EmergencyContact(role: role)) }
                    }
                }
            } label: {
                FormIconLabel(title: String(localized: "Add contact"), symbol: "plus.circle.fill", color: EditorSection.contacts.color)
            }
        }
    }
}

// MARK: - Gallery

struct GalleryForm: View {
    @Binding var pet: Pet
    var track: (String) -> Void
    @State private var picking = false

    var body: some View {
        Section {
            ForEach($pet.gallery) { $photo in
                HStack(spacing: 14) {
                    if let image = PhotoStore.image(named: photo.fileName) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 70, height: 70)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    TextField("Caption (e.g. Harness)", text: $photo.caption)
                }
            }
            .onDelete { pet.gallery.remove(atOffsets: $0) }

            Button { picking = true } label: {
                FormIconLabel(title: String(localized: "Add photo"), symbol: "camera.fill", color: EditorSection.gallery.color)
            }
            .photoSource(isPresented: $picking) { image in
                if let name = PhotoStore.save(image) {
                    track(name)
                    pet.gallery.append(PetPhoto(fileName: name))
                }
            }
        } footer: {
            Text("Food bags, medication bottles, the harness, favorite toys — anything that helps the sitter.")
        }
    }
}

import SwiftUI

struct SessionsView: View {
    @Environment(PetStore.self) private var store
    @State private var editing: SittingSession?
    @State private var sharing: SittingSession?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if store.sessions.isEmpty {
                        emptyState
                    } else {
                        group(String(localized: "Happening now"), store.sessions.filter { $0.status == .active })
                        group(String(localized: "Upcoming"), store.sessions.filter { $0.status == .upcoming }.sorted { $0.start < $1.start })
                        group(String(localized: "Past"), store.sessions.filter { $0.status == .past })
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .readableWidth()
            }
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle("Sessions")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("New session", systemImage: "plus") { newSession() }
                        .disabled(store.pets.isEmpty)
                }
            }
            .sheet(item: $editing) { session in
                SessionEditorSheet(session: session)
            }
            .sheet(item: $sharing) { session in
                ShareComposerView(initialPetIDs: session.petIDs, session: session)
            }
        }
    }

    @ViewBuilder
    private func group(_ title: String, _ sessions: [SittingSession]) -> some View {
        if !sessions.isEmpty {
            Text(title.uppercased())
                .font(.rounded(.caption, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(Palette.inkSecondary)
                .padding(.top, 8)
            ForEach(sessions) { session in
                SessionCard(session: session, pets: session.petIDs.compactMap { store.pet(id: $0) }) {
                    sharing = session
                }
                .onTapGesture { editing = session }
                .contextMenu {
                    Button("Edit", systemImage: "pencil") { editing = session }
                    Button("Share care package", systemImage: "square.and.arrow.up") { sharing = session }
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        withAnimation { store.delete(session) }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 22) {
            ZStack {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(PetTheme.ocean.gradient)
                    .frame(width: 150, height: 150)
                    .rotationEffect(.degrees(-8))
                    .opacity(0.35)
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(Palette.brandGradient)
                    .frame(width: 150, height: 150)
                    .rotationEffect(.degrees(6))
                    .overlay {
                        VStack(spacing: 4) {
                            Text(Date.now.formatted(.dateTime.month(.abbreviated)).uppercased())
                                .font(.rounded(.headline, weight: .heavy))
                            Text(Date.now.formatted(.dateTime.day()))
                                .font(.rounded(size: 56, weight: .heavy))
                        }
                        .foregroundStyle(.white)
                        .rotationEffect(.degrees(6))
                    }
                    .shadow(color: Palette.ember.opacity(0.35), radius: 20, y: 10)
            }
            .padding(.top, 40)

            VStack(spacing: 8) {
                Text("Going away?")
                    .font(.rounded(size: 28, weight: .heavy))
                    .foregroundStyle(Palette.ink)
                Text("Create a sitting session: pick the pets, the dates and temporary notes for this stay — without touching their permanent profiles.")
                    .font(.rounded(.body))
                    .foregroundStyle(Palette.inkSecondary)
                    .multilineTextAlignment(.center)
            }

            Button { newSession() } label: {
                Label("Plan a sitting session", systemImage: "calendar.badge.plus")
            }
            .buttonStyle(PrimaryCapsuleStyle())
            .disabled(store.pets.isEmpty)
            .opacity(store.pets.isEmpty ? 0.5 : 1)

            if store.pets.isEmpty {
                Text("Add a pet first in My Pets.")
                    .font(.rounded(.footnote))
                    .foregroundStyle(Palette.inkTertiary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func newSession() {
        var session = SittingSession()
        session.petIDs = store.pets.map(\.id)
        session.title = String(localized: "Weekend getaway")
        editing = session
    }
}

struct SessionCard: View {
    var session: SittingSession
    var pets: [Pet]
    var share: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    statusPill
                    Text(session.displayTitle)
                        .font(.rounded(.title3, weight: .bold))
                        .foregroundStyle(Palette.ink)
                    Label(session.dateRangeText, systemImage: "calendar")
                        .font(.rounded(.subheadline, weight: .medium))
                        .foregroundStyle(Palette.inkSecondary)
                    if !session.sitterName.isEmpty {
                        Label("With \(session.sitterName)", systemImage: "person.fill")
                            .font(.rounded(.subheadline, weight: .medium))
                            .foregroundStyle(Palette.inkSecondary)
                    }
                }
                Spacer()
                if session.nights > 0 {
                    VStack(spacing: 0) {
                        Text("\(session.nights)")
                            .font(.rounded(size: 30, weight: .heavy))
                        Text(session.nights == 1 ? String(localized: "night") : String(localized: "nights"))
                            .font(.rounded(.caption, weight: .semibold))
                    }
                    .foregroundStyle(Palette.ember)
                    .frame(width: 72, height: 72)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.ember.opacity(0.1)))
                }
            }

            HStack {
                AvatarStack(pets: pets, size: 38)
                Text(pets.map(\.displayName).formatted(.list(type: .and)))
                    .font(.rounded(.subheadline, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Spacer()
                Button(action: share) {
                    Label("Share", systemImage: "paperplane.fill")
                        .font(.rounded(.subheadline, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Palette.brandGradient))
                }
                .buttonStyle(PressableStyle())
            }
        }
        .card(padding: 18)
        .opacity(session.status == .past ? 0.7 : 1)
    }

    @ViewBuilder
    private var statusPill: some View {
        switch session.status {
        case .active: Pill(text: String(localized: "Happening now"), symbol: "dot.radiowaves.left.and.right", tint: Palette.success, style: .solid)
        case .upcoming: Pill(text: String(localized: "Upcoming"), symbol: "clock.fill", tint: Palette.sky)
        case .past: Pill(text: String(localized: "Completed"), symbol: "checkmark", tint: Palette.inkSecondary)
        }
    }
}

struct SessionEditorSheet: View {
    @Environment(PetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: SittingSession

    init(session: SittingSession) {
        _draft = State(initialValue: session)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title (e.g. Weekend at the cottage)", text: $draft.title)
                        .font(.rounded(.title3, weight: .semibold))
                }

                Section("Pets") {
                    ForEach(store.pets) { pet in
                        Button {
                            withAnimation(.snappy) {
                                if draft.petIDs.contains(pet.id) {
                                    draft.petIDs.removeAll { $0 == pet.id }
                                } else {
                                    draft.petIDs.append(pet.id)
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                PetAvatar(pet: pet, size: 40, ring: false)
                                VStack(alignment: .leading) {
                                    Text(pet.displayName).font(.rounded(.body, weight: .semibold)).foregroundStyle(Palette.ink)
                                    Text(pet.subtitle).font(.rounded(.caption)).foregroundStyle(Palette.inkSecondary)
                                }
                                Spacer()
                                Image(systemName: draft.petIDs.contains(pet.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(draft.petIDs.contains(pet.id) ? pet.theme.primary : Palette.hairline)
                            }
                        }
                    }
                }

                Section("Dates") {
                    DatePicker("From", selection: $draft.start, displayedComponents: .date)
                    DatePicker("To", selection: $draft.end, in: draft.start..., displayedComponents: .date)
                }

                Section("Sitter") {
                    TextField("Sitter's name", text: $draft.sitterName)
                        .textContentType(.name)
                    TextField("Sitter's phone", text: $draft.sitterPhone)
                        .keyboardType(.phonePad)
                }

                Section {
                    TextField("Notes for this stay only…", text: $draft.notes, axis: .vertical)
                        .lineLimit(4...12)
                } header: {
                    Text("Temporary instructions")
                } footer: {
                    Text("e.g. “Luna is on antibiotics until Sunday” or “Spare key is under the blue pot”. These notes are only added to this session's care package.")
                }

                ShareOptionsSection(options: $draft.options)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.canvas)
            .navigationTitle(store.sessions.contains { $0.id == draft.id } ? String(localized: "Edit Session") : String(localized: "New Session"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", systemImage: "checkmark") {
                        if draft.end < draft.start { draft.end = draft.start }
                        store.upsert(draft)
                        dismiss()
                    }
                    .disabled(draft.petIDs.isEmpty)
                }
            }
            .onChange(of: draft.start) { _, newStart in
                if draft.end < newStart { draft.end = newStart }
            }
        }
    }
}

struct ShareOptionsSection: View {
    @Binding var options: ShareOptions

    var body: some View {
        Section {
            Toggle(isOn: $options.includePhotos) { FormIconLabel(title: String(localized: "Photos"), symbol: "photo.fill", color: EditorSection.gallery.color) }
            Toggle(isOn: $options.includeIdentification) { FormIconLabel(title: String(localized: "Microchip & ID"), symbol: "wave.3.right", color: Palette.success) }
            Toggle(isOn: $options.includeSchedule) { FormIconLabel(title: String(localized: "Daily schedule"), symbol: "clock.fill", color: EditorSection.routine.color) }
            Toggle(isOn: $options.includeFeeding) { FormIconLabel(title: String(localized: "Feeding"), symbol: "fork.knife", color: EditorSection.feeding.color) }
            Toggle(isOn: $options.includeMedication) { FormIconLabel(title: String(localized: "Medication"), symbol: "pills.fill", color: EditorSection.medication.color) }
            Toggle(isOn: $options.includeHealth) { FormIconLabel(title: String(localized: "Health"), symbol: "heart.text.clipboard.fill", color: EditorSection.health.color) }
            Toggle(isOn: $options.includeBehavior) { FormIconLabel(title: String(localized: "Behavior"), symbol: "face.smiling.inverse", color: EditorSection.behavior.color) }
            Toggle(isOn: $options.includeContacts) { FormIconLabel(title: String(localized: "Contacts"), symbol: "phone.fill", color: EditorSection.contacts.color) }
            Toggle(isOn: $options.includeInstructions) { FormIconLabel(title: String(localized: "Special instructions"), symbol: "note.text", color: EditorSection.instructions.color) }
        } header: {
            Text("What to share")
        }
        .tint(Palette.ember)
    }
}

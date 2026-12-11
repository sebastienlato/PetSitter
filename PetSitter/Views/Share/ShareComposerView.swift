import PDFKit
import SwiftUI

struct ShareComposerView: View {
    @Environment(PetStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let session: SittingSession?
    @State private var selected: Set<UUID>
    @State private var format: ShareFormat = .passport
    @State private var options: ShareOptions
    @State private var result = ExportResult()
    @State private var isGenerating = true
    @State private var previewItem: PreviewItem?
    @State private var copied = false

    init(initialPetIDs: [UUID], session: SittingSession? = nil) {
        self.session = session
        _selected = State(initialValue: Set(initialPetIDs))
        _options = State(initialValue: session?.options ?? ShareOptions())
    }

    private var selectedPets: [Pet] { store.pets.filter { selected.contains($0.id) } }

    private struct GenerationKey: Hashable {
        var selected: Set<UUID>
        var format: ShareFormat
        var options: ShareOptions
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    if let session { sessionBanner(session) }
                    petsPicker
                    formatPicker
                    preview
                    includes
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 120)
                .readableWidth()
            }
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(session == nil ? String(localized: "Share Care Info") : String(localized: "Share Care Package"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) { shareBar }
            .task(id: GenerationKey(selected: selected, format: format, options: options)) {
                isGenerating = true
                try? await Task.sleep(for: .milliseconds(180))
                guard !Task.isCancelled else { return }
                let pets = selectedPets
                result = pets.isEmpty ? ExportResult() :
                    ExportService.export(format: format, pets: pets, options: options, session: session, store: store)
                withAnimation(.easeOut(duration: 0.2)) { isGenerating = false }
            }
            .sheet(item: $previewItem) { item in
                PDFPreviewSheet(url: item.url)
                    .presentationSizing(.page)
            }
        }
        // Full-height sheet on iPad so the preview has room.
        .presentationSizing(.page)
    }

    // MARK: Session banner

    private func sessionBanner(_ session: SittingSession) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "calendar")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(.white.opacity(0.22)))
            VStack(alignment: .leading, spacing: 3) {
                Text(session.displayTitle).font(.rounded(.headline, weight: .bold))
                Text(session.dateRangeText + (session.sitterName.isEmpty ? "" : " · " + String(localized: "for \(session.sitterName)")))
                    .font(.rounded(.subheadline, weight: .medium))
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            Spacer()
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Palette.brandGradient))
        .shadow(color: Palette.ember.opacity(0.3), radius: 14, y: 6)
    }

    // MARK: Pets

    private var petsPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: String(localized: "Who's being cared for?"), subtitle: String(localized: "\(selected.count) of \(store.pets.count) selected"))
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(store.pets) { pet in
                        let isOn = selected.contains(pet.id)
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                if isOn { selected.remove(pet.id) } else { selected.insert(pet.id) }
                            }
                        } label: {
                            VStack(spacing: 8) {
                                PetAvatar(pet: pet, size: 72, ring: false)
                                    .overlay(Circle().strokeBorder(isOn ? pet.theme.primary : .clear, lineWidth: 3).padding(-5))
                                    .overlay(alignment: .bottomTrailing) {
                                        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundStyle(isOn ? pet.theme.primary : Palette.inkTertiary)
                                            .background(Circle().fill(Palette.surface))
                                            .offset(x: 4, y: 4)
                                    }
                                    .saturation(isOn ? 1 : 0.2)
                                    .opacity(isOn ? 1 : 0.6)
                                Text(pet.displayName)
                                    .font(.rounded(.subheadline, weight: .semibold))
                                    .foregroundStyle(isOn ? Palette.ink : Palette.inkSecondary)
                            }
                            .padding(6)
                        }
                        .buttonStyle(PressableStyle())
                        .accessibilityLabel(pet.displayName)
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 2)
            }
            .scrollClipDisabled()
        }
    }

    // MARK: Format

    private var formatPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: String(localized: "Format"))
            HStack(spacing: 10) {
                ForEach(ShareFormat.allCases) { item in
                    let isOn = item == format
                    Button {
                        withAnimation(.spring(response: 0.3)) { format = item }
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(isOn ? .white : Palette.ember)
                                .frame(width: 40, height: 40)
                                .background(
                                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                                        .fill(isOn ? AnyShapeStyle(.white.opacity(0.22)) : AnyShapeStyle(Palette.ember.opacity(0.12)))
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.rounded(.subheadline, weight: .bold))
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(item.subtitle)
                                    .font(.rounded(.caption2, weight: .medium))
                                    .opacity(0.8)
                                    .lineLimit(2, reservesSpace: true)
                            }
                        }
                        .foregroundStyle(isOn ? .white : Palette.ink)
                        .padding(12)
                        .frame(maxWidth: .infinity, minHeight: 128, maxHeight: .infinity, alignment: .topLeading)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(isOn ? AnyShapeStyle(Palette.brandGradient) : AnyShapeStyle(Palette.surface))
                                .shadow(color: isOn ? Palette.ember.opacity(0.35) : .black.opacity(0.05), radius: isOn ? 12 : 8, y: 4)
                        )
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Preview

    private var preview: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: String(localized: "Preview"), subtitle: previewSubtitle)
            Group {
                if selected.isEmpty {
                    Text("Select at least one pet to share.")
                        .font(.rounded(.subheadline))
                        .foregroundStyle(Palette.inkSecondary)
                        .frame(maxWidth: .infinity, minHeight: 160)
                        .card()
                } else {
                    switch format {
                    case .passport: passportPreview
                    case .card: cardPreview
                    case .text: textPreview
                    }
                }
            }
            .opacity(isGenerating ? 0.4 : 1)
            .overlay {
                if isGenerating, !selected.isEmpty { ProgressView().controlSize(.large) }
            }
        }
    }

    private var previewSubtitle: String {
        switch format {
        case .passport: String(localized: "\(result.previews.count) pages · tap to open")
        case .card: String(localized: "\(result.previews.count) images")
        case .text: String(localized: "Works in any messaging app")
        }
    }

    private var passportPreview: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(result.previews.indices, id: \.self) { index in
                    Image(uiImage: result.previews[index])
                        .resizable()
                        .aspectRatio(612.0 / 792.0, contentMode: .fit)
                        .frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .shadow(color: .black.opacity(0.14), radius: 12, y: 6)
                        .onTapGesture { previewItem = result.urls.first.map { PreviewItem(url: $0) } }
                }
                if result.previews.isEmpty {
                    RoundedRectangle(cornerRadius: 10).fill(Palette.surface).frame(width: 232, height: 300)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 2)
        }
        .scrollClipDisabled()
    }

    private var cardPreview: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(result.previews.indices, id: \.self) { index in
                    Image(uiImage: result.previews[index])
                        .resizable()
                        .scaledToFit()
                        .frame(width: 270)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: .black.opacity(0.14), radius: 12, y: 6)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 2)
        }
        .scrollClipDisabled()
    }

    private var textPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView {
                Text(result.text ?? "")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .frame(height: 280)
            Button {
                UIPasteboard.general.string = result.text
                withAnimation { copied = true }
                Task {
                    try? await Task.sleep(for: .seconds(1.5))
                    withAnimation { copied = false }
                }
            } label: {
                Label(copied ? String(localized: "Copied!") : String(localized: "Copy text"), systemImage: copied ? "checkmark" : "doc.on.doc")
                    .font(.rounded(.subheadline, weight: .semibold))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.bordered)
            .tint(Palette.ember)
        }
        .card()
    }

    // MARK: Includes

    private var includes: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: String(localized: "What to include"), subtitle: String(localized: "Choose what the sitter receives"))
            FlowRow(spacing: 8) {
                toggleChip(String(localized: "Photos"), "photo.fill", EditorSection.gallery.color, $options.includePhotos)
                toggleChip(String(localized: "Schedule"), "clock.fill", EditorSection.routine.color, $options.includeSchedule)
                toggleChip(String(localized: "Feeding"), "fork.knife", EditorSection.feeding.color, $options.includeFeeding)
                toggleChip(String(localized: "Medication"), "pills.fill", EditorSection.medication.color, $options.includeMedication)
                toggleChip(String(localized: "Health"), "heart.fill", EditorSection.health.color, $options.includeHealth)
                toggleChip(String(localized: "Behavior"), "face.smiling.inverse", EditorSection.behavior.color, $options.includeBehavior)
                toggleChip(String(localized: "Contacts"), "phone.fill", EditorSection.contacts.color, $options.includeContacts)
                toggleChip(String(localized: "Instructions"), "note.text", EditorSection.instructions.color, $options.includeInstructions)
                toggleChip(String(localized: "Microchip"), "wave.3.right", Palette.success, $options.includeIdentification)
            }
        }
    }

    private func toggleChip(_ title: String, _ symbol: String, _ color: Color, _ isOn: Binding<Bool>) -> some View {
        Button {
            withAnimation(.snappy) { isOn.wrappedValue.toggle() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: isOn.wrappedValue ? symbol : "minus.circle")
                    .font(.system(size: 12, weight: .bold))
                Text(title).font(.rounded(.subheadline, weight: .semibold))
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .foregroundStyle(isOn.wrappedValue ? .white : Palette.inkSecondary)
            .background(
                Capsule().fill(isOn.wrappedValue ? AnyShapeStyle(color) : AnyShapeStyle(Palette.surfaceSunken))
            )
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(title)
        .accessibilityValue(isOn.wrappedValue ? Text("Included") : Text("Not included"))
    }

    // MARK: Share bar

    private var shareBar: some View {
        VStack(spacing: 8) {
            Group {
                if let text = result.text, format == .text {
                    ShareLink(item: text) { shareLabel }
                } else if !result.urls.isEmpty {
                    ShareLink(items: result.urls) { shareLabel }
                } else {
                    shareLabel.opacity(0.5)
                }
            }
            .buttonStyle(PressableStyle())
            .disabled(isGenerating || selected.isEmpty)

            Text("Sent as a snapshot. Share again if anything changes.")
                .font(.rounded(.caption2, weight: .medium))
                .foregroundStyle(Palette.inkTertiary)
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(colors: [Palette.canvas.opacity(0), Palette.canvas, Palette.canvas], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        )
    }

    private var shareLabel: some View {
        HStack(spacing: 10) {
            Image(systemName: "paperplane.fill")
            Text(shareTitle)
        }
        .font(.rounded(.headline, weight: .semibold))
        .foregroundStyle(.white)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Capsule().fill(Palette.brandGradient))
        .shadow(color: Palette.ember.opacity(0.35), radius: 16, y: 8)
    }

    private var shareTitle: String {
        let names = selectedPets.map(\.displayName)
        let who = names.count <= 2 ? names.formatted(.list(type: .and)) : String(localized: "\(names.count) pets")
        switch format {
        case .passport: return names.count == 1 ? String(localized: "Send \(who)'s Passport") : String(localized: "Send Passport for \(who)")
        case .card: return names.count > 1 ? String(localized: "Send \(names.count) Care Cards") : String(localized: "Send Care Card")
        case .text: return String(localized: "Send as Text")
        }
    }
}

struct PreviewItem: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

// MARK: - PDF preview

struct PDFPreviewSheet: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            PDFKitView(url: url)
                .ignoresSafeArea(edges: .bottom)
                .background(Color(white: 0.92))
                .navigationTitle(url.deletingPathExtension().lastPathComponent)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done", systemImage: "xmark") { dismiss() }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: url)
                    }
                }
        }
    }
}

struct PDFKitView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = PDFDocument(url: url)
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.pageShadowsEnabled = true
        view.backgroundColor = UIColor(white: 0.92, alpha: 1)
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {}
}

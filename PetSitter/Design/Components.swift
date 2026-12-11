import PhotosUI
import SwiftUI
import UIKit

// MARK: - Pet imagery

/// The pet's photo, or a signature gradient with the species glyph when there is no photo yet.
struct PetArtwork: View {
    // Decorative: the pet's name is always shown next to it.
    var fileName: String?
    var theme: PetTheme
    var species: Species
    var glyphScale: CGFloat = 0.38
    /// Glyph offset as a fraction of the artwork's width and height.
    var glyphOffset: CGPoint = .zero

    var body: some View {
        GeometryReader { geo in
            if let image = PhotoStore.image(named: fileName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            } else {
                ZStack {
                    theme.gradient
                    Circle()
                        .fill(.white.opacity(0.14))
                        .frame(width: geo.size.width * 0.9)
                        .offset(x: geo.size.width * 0.32, y: -geo.size.height * 0.28)
                    Circle()
                        .fill(.white.opacity(0.10))
                        .frame(width: geo.size.width * 0.6)
                        .offset(x: -geo.size.width * 0.35, y: geo.size.height * 0.35)
                    Image(systemName: species.symbol)
                        .font(.system(size: min(geo.size.width, geo.size.height) * glyphScale, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.95))
                        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                        .offset(x: geo.size.width * glyphOffset.x, y: geo.size.height * glyphOffset.y)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .accessibilityHidden(true)
    }
}

struct PetAvatar: View {
    var pet: Pet
    var size: CGFloat = 44
    var ring: Bool = true

    var body: some View {
        PetArtwork(fileName: pet.photoFileName, theme: pet.theme, species: pet.species, glyphScale: 0.5)
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay {
                if ring {
                    Circle().strokeBorder(Palette.surface, lineWidth: max(2, size * 0.06))
                }
            }
            .shadow(color: pet.theme.primary.opacity(0.25), radius: size * 0.12, y: size * 0.06)
    }
}

/// Overlapping avatars, e.g. for a session with several pets.
struct AvatarStack: View {
    var pets: [Pet]
    var size: CGFloat = 36

    var body: some View {
        HStack(spacing: -size * 0.32) {
            ForEach(pets.prefix(4)) { pet in
                PetAvatar(pet: pet, size: size)
            }
            if pets.count > 4 {
                Text("+\(pets.count - 4)")
                    .font(.rounded(size: size * 0.36, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .frame(width: size, height: size)
                    .background(Circle().fill(Palette.surfaceSunken))
                    .overlay(Circle().strokeBorder(Palette.surface, lineWidth: 2))
            }
        }
    }
}

// MARK: - Small building blocks

struct Pill: View {
    var text: String
    var symbol: String? = nil
    var tint: Color = Palette.ember
    var style: Style = .soft

    enum Style { case soft, solid, glass }

    var body: some View {
        HStack(spacing: 5) {
            if let symbol { Image(systemName: symbol).font(.system(size: 11, weight: .bold)) }
            Text(text).font(.rounded(.caption, weight: .semibold)).lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .foregroundStyle(style == .soft ? tint : .white)
        .background {
            switch style {
            case .soft: Capsule().fill(tint.opacity(0.14))
            case .solid: Capsule().fill(tint)
            case .glass: Capsule().fill(.ultraThinMaterial).environment(\.colorScheme, .dark)
            }
        }
    }
}

struct IconBadge: View {
    var symbol: String
    var color: Color
    var size: CGFloat = 38

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
                    .fill(LinearGradient(colors: [color.opacity(0.85), color], startPoint: .top, endPoint: .bottom))
            )
            .shadow(color: color.opacity(0.3), radius: 6, y: 3)
    }
}

struct SectionTitle: View {
    var title: String
    var subtitle: String? = nil
    var trailing: AnyView? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.rounded(.title3, weight: .bold))
                    .foregroundStyle(Palette.ink)
                if let subtitle {
                    Text(subtitle)
                        .font(.rounded(.subheadline))
                        .foregroundStyle(Palette.inkSecondary)
                }
            }
            Spacer()
            trailing
        }
    }
}

struct LabeledText: View {
    var label: String
    var value: String
    var symbol: String? = nil

    var body: some View {
        if !value.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    if let symbol {
                        Image(systemName: symbol).font(.system(size: 11, weight: .bold))
                    }
                    Text(label.uppercased())
                        .font(.rounded(.caption2, weight: .bold))
                        .tracking(0.8)
                }
                .foregroundStyle(Palette.inkTertiary)
                Text(value)
                    .font(.rounded(.body))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct EmptySectionButton: View {
    var title: String
    var symbol: String
    var color: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                IconBadge(symbol: symbol, color: color.opacity(0.9), size: 36)
                Text(title)
                    .font(.rounded(.body, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundStyle(color)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                    .foregroundStyle(color.opacity(0.4))
            )
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: - Photo picking

/// Lets the user take a picture or choose one from the library.
struct PhotoSourceModifier: ViewModifier {
    @Binding var isPresented: Bool
    var onImage: (UIImage) -> Void

    @State private var showLibrary = false
    @State private var showCamera = false
    @State private var item: PhotosPickerItem?

    func body(content: Content) -> some View {
        content
            .confirmationDialog("Add a photo", isPresented: $isPresented, titleVisibility: .visible) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Take Photo") { showCamera = true }
                }
                Button("Choose from Library") { showLibrary = true }
            }
            .photosPicker(isPresented: $showLibrary, selection: $item, matching: .images)
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { image in onImage(image) }
                    .ignoresSafeArea()
            }
            .onChange(of: item) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        onImage(image)
                    }
                    item = nil
                }
            }
    }
}

extension View {
    func photoSource(isPresented: Binding<Bool>, onImage: @escaping (UIImage) -> Void) -> some View {
        modifier(PhotoSourceModifier(isPresented: isPresented, onImage: onImage))
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    var onImage: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage { parent.onImage(image) }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Progress ring

struct ProgressRing: View {
    var progress: Double
    var lineWidth: CGFloat = 10
    var gradient: [Color] = [Color(hex: 0xFFA15C), Color(hex: 0xFF5A5F)]

    var body: some View {
        ZStack {
            Circle().stroke(Palette.surfaceSunken, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0.001, progress))
                .stroke(AngularGradient(colors: gradient + [gradient[0]], center: .center),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
        }
    }
}

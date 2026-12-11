import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(PetStore.self) private var store
    @State private var backupItem: BackupItem?
    @State private var importing = false
    @State private var message: String?
    @State private var confirmErase = false

    struct BackupItem: Identifiable {
        let url: URL
        var id: String { url.absoluteString }
    }

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
                Section {
                    header
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Section {
                    TextField("Your name", text: $store.settings.ownerName)
                        .textContentType(.name)
                    TextField("Phone", text: $store.settings.ownerPhone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                    TextField("Email", text: $store.settings.ownerEmail)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("Owner profile")
                } footer: {
                    Text("Added as the owner contact on every pet's care passport, so you only type it once.")
                }

                Section {
                    Toggle(isOn: $store.settings.appLockEnabled) {
                        FormIconLabel(title: String(localized: "Lock with Face ID"), symbol: "faceid", color: Palette.sky)
                    }
                    .tint(Palette.ember)
                } header: {
                    Text("Privacy")
                } footer: {
                    Text("Your data never leaves this iPhone unless you share it yourself.")
                }

                Section {
                    Button {
                        do {
                            backupItem = BackupItem(url: try store.makeBackup())
                        } catch {
                            message = String(localized: "The backup could not be created: \(error.localizedDescription)")
                        }
                    } label: {
                        FormIconLabel(title: String(localized: "Export backup"), symbol: "arrow.up.doc.fill", color: Palette.success)
                    }
                    Button { importing = true } label: {
                        FormIconLabel(title: String(localized: "Restore from backup"), symbol: "arrow.down.doc.fill", color: Palette.violet)
                    }
                } header: {
                    Text("Backup")
                } footer: {
                    Text("A single file with every pet, photo and session. Save it to Files or AirDrop it to your new iPhone.")
                }

                Section("Data") {
                    Button {
                        withAnimation { store.loadSamples() }
                        message = String(localized: "Charlie, Luna and Milo have joined the family.")
                    } label: {
                        FormIconLabel(title: String(localized: "Add sample pets"), symbol: "sparkles", color: Palette.warning)
                    }
                    Button(role: .destructive) { confirmErase = true } label: {
                        Label("Erase all data", systemImage: "trash.fill")
                            .foregroundStyle(Palette.danger)
                    }
                }

                Section {
                    VStack(spacing: 6) {
                        Text("No accounts. No subscriptions. No servers. No tracking.")
                            .font(.rounded(.footnote, weight: .semibold))
                            .foregroundStyle(Palette.inkSecondary)
                            .multilineTextAlignment(.center)
                        Text("Version \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")")
                            .font(.rounded(.caption2))
                            .foregroundStyle(Palette.inkTertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.clear)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle("Settings")
            .sheet(item: $backupItem) { item in
                ActivityView(items: [item.url])
                    .presentationDetents([.medium, .large])
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    do {
                        let count = try store.restore(from: url)
                        message = String(localized: "Restored \(count) pets.")
                    } catch {
                        message = String(localized: "This file is not a valid PetSitter backup.")
                    }
                case .failure(let error):
                    message = error.localizedDescription
                }
            }
            .alert("PetSitter", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") { message = nil }
            } message: {
                Text(message ?? "")
            }
            .confirmationDialog("Erase all data?", isPresented: $confirmErase, titleVisibility: .visible) {
                Button("Erase everything", role: .destructive) { withAnimation { store.eraseEverything() } }
            } message: {
                Text("All pets, photos and sessions will be permanently deleted from this iPhone. Export a backup first if you want to keep them.")
            }
        }
    }

    private var header: some View {
        HStack(spacing: 16) {
            Image(systemName: "pawprint.fill")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.brandGradient))
                .shadow(color: Palette.ember.opacity(0.35), radius: 12, y: 6)
            VStack(alignment: .leading, spacing: 4) {
                Text("PetSitter")
                    .font(.rounded(.title2, weight: .heavy))
                    .foregroundStyle(Palette.ink)
                Text("Their care. One tap away.")
                    .font(.rounded(.subheadline, weight: .medium))
                    .foregroundStyle(Palette.inkSecondary)
                HStack(spacing: 6) {
                    Pill(text: String(localized: "\(store.pets.count) pets"), symbol: "pawprint.fill")
                    Pill(text: String(localized: "100% offline"), symbol: "wifi.slash", tint: Palette.success)
                }
                .padding(.top, 2)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

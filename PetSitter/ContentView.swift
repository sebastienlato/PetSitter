import LocalAuthentication
import SwiftUI

enum AppTab: String, Hashable {
    case pets, today, sessions, settings
}

struct ContentView: View {
    @Environment(PetStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab: AppTab = .pets
    @State private var isLocked = false

    var body: some View {
        TabView(selection: $tab) {
            Tab("My Pets", systemImage: "pawprint.fill", value: AppTab.pets) {
                PetsListView()
            }
            Tab("Today", systemImage: "checklist", value: AppTab.today) {
                TodayView()
            }
            Tab("Sessions", systemImage: "calendar", value: AppTab.sessions) {
                SessionsView()
            }
            Tab("Settings", systemImage: "gearshape.fill", value: AppTab.settings) {
                SettingsView()
            }
        }
        .tint(Palette.ember)
        .overlay {
            if isLocked {
                LockView(unlock: unlock)
                    .transition(.opacity)
            }
        }
        .onAppear {
            #if DEBUG
            applyDemoArguments()
            #endif
            if store.settings.appLockEnabled {
                isLocked = true
                unlock()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard store.settings.appLockEnabled else { return }
            if phase == .background { isLocked = true }
            if phase == .active, isLocked { unlock() }
        }
    }

    #if DEBUG
    /// Debug-only hooks for reproducible App Store screenshots:
    /// `-demo` seeds sample pets, a session and a few completed tasks; `-tab today` picks the tab.
    private func applyDemoArguments() {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-demo"), store.pets.isEmpty {
            store.loadSamples()
            store.settings.ownerName = "Alex Martin"
            store.settings.ownerPhone = "(514) 555-0107"
            let pets = store.pets
            var session = SittingSession()
            session.title = String(localized: "Weekend at the cottage")
            session.petIDs = pets.prefix(2).map(\.id)
            let friday = Calendar.current.nextDate(after: .now, matching: DateComponents(weekday: 6), matchingPolicy: .nextTime) ?? .now
            session.start = Calendar.current.startOfDay(for: friday)
            session.end = Calendar.current.date(byAdding: .day, value: 2, to: session.start) ?? session.start
            session.sitterName = "Emma"
            session.notes = String(localized: "Luna is on ear drops until Sunday. The spare key is under the blue flower pot.")
            store.upsert(session)
            let entries = pets.flatMap(\.timeline).sorted { $0.time < $1.time }
            entries.prefix(6).forEach { store.toggle($0) }
        }
        if let index = args.firstIndex(of: "-tab"), index + 1 < args.count, let value = AppTab(rawValue: args[index + 1]) {
            tab = value
        }
    }
    #endif

    private func unlock() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            isLocked = false
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: String(localized: "Unlock your pets' care information")) { success, _ in
            Task { @MainActor in
                if success {
                    withAnimation(.easeOut(duration: 0.25)) { isLocked = false }
                }
            }
        }
    }
}

struct LockView: View {
    var unlock: () -> Void

    var body: some View {
        ZStack {
            Palette.canvas.ignoresSafeArea()
            VStack(spacing: 22) {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 96, height: 96)
                    .background(Circle().fill(Palette.brandGradient))
                    .shadow(color: Palette.ember.opacity(0.4), radius: 20, y: 10)
                Text("PetSitter is locked")
                    .font(.rounded(.title2, weight: .bold))
                    .foregroundStyle(Palette.ink)
                Button("Unlock", systemImage: "faceid", action: unlock)
                    .buttonStyle(PrimaryCapsuleStyle())
                    .frame(maxWidth: 220)
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(PetStore())
}

import SwiftUI

struct TodayView: View {
    @Environment(PetStore.self) private var store
    @State private var filter: UUID?

    private struct Item: Identifiable {
        let entry: TimelineEntry
        let pet: Pet
        var id: String { entry.id }
    }

    private var items: [Item] {
        var result: [Item] = []
        for pet in store.pets where filter == nil || pet.id == filter {
            for entry in pet.timeline {
                result.append(Item(entry: entry, pet: pet))
            }
        }
        result.sort { lhs, rhs in
            if lhs.entry.time == rhs.entry.time { return lhs.pet.name < rhs.pet.name }
            return lhs.entry.time < rhs.entry.time
        }
        return result
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if store.pets.isEmpty || items.isEmpty && filter == nil {
                        ContentUnavailableView {
                            Label("Nothing scheduled", systemImage: "calendar.badge.clock")
                        } description: {
                            Text("Add meals, medication and routines to your pets to see their day here.")
                        }
                        .padding(.top, 60)
                    } else {
                        summaryCard
                        if store.pets.count > 1 { filterChips }
                        timeline
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 30)
                .readableWidth()
            }
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle("Today")
        }
    }

    // MARK: Summary

    private var summaryCard: some View {
        let list = items
        let done = list.filter { store.isDone($0.entry) }.count
        let progress = list.isEmpty ? 0 : Double(done) / Double(list.count)
        return HStack(spacing: 20) {
            ZStack {
                ProgressRing(progress: progress, lineWidth: 12)
                VStack(spacing: 0) {
                    Text("\(Int(progress * 100))%")
                        .font(.rounded(.title2, weight: .heavy))
                        .foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                    Text("done").font(.rounded(.caption2, weight: .semibold)).foregroundStyle(Palette.inkSecondary)
                }
            }
            .frame(width: 96, height: 96)

            VStack(alignment: .leading, spacing: 6) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                    .font(.rounded(.caption, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(Palette.ember)
                Text(headline(done: done, total: list.count))
                    .font(.rounded(.title3, weight: .bold))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(done) of \(list.count) care tasks completed")
                    .font(.rounded(.subheadline))
                    .foregroundStyle(Palette.inkSecondary)
            }
            Spacer(minLength: 0)
        }
        .card(padding: 20)
    }

    private func headline(done: Int, total: Int) -> String {
        if total == 0 { return String(localized: "A quiet day") }
        if done == total { return String(localized: "Everyone is happy and cared for 🎉") }
        if done == 0 { return String(localized: "Let's take care of the family") }
        return String(localized: "Great job, keep it going!")
    }

    // MARK: Filter

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                chip(title: String(localized: "Everyone"), isOn: filter == nil) {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Palette.brandGradient))
                } action: { filter = nil }

                ForEach(store.pets) { pet in
                    chip(title: pet.displayName, isOn: filter == pet.id) {
                        PetAvatar(pet: pet, size: 26, ring: false)
                    } action: { filter = pet.id }
                }
            }
            .padding(.vertical, 4)
        }
        .scrollClipDisabled()
    }

    private func chip<Icon: View>(title: String, isOn: Bool, @ViewBuilder icon: () -> Icon, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.spring(response: 0.35)) { action() }
        } label: {
            HStack(spacing: 8) {
                icon()
                Text(title).font(.rounded(.subheadline, weight: .semibold))
            }
            .padding(.leading, 5)
            .padding(.trailing, 14)
            .padding(.vertical, 5)
            .foregroundStyle(isOn ? .white : Palette.ink)
            .background(Capsule().fill(isOn ? AnyShapeStyle(Palette.ink) : AnyShapeStyle(Palette.surface)))
            .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
        }
        .buttonStyle(PressableStyle())
    }

    // MARK: Timeline

    private var timeline: some View {
        let list = items
        let now = TimeOfDay.now
        let nowIndex = list.firstIndex { $0.entry.time > now } ?? list.count
        return VStack(spacing: 0) {
            ForEach(Array(list.enumerated()), id: \.element.id) { index, item in
                if index == nowIndex { nowMarker }
                TodayRow(
                    entry: item.entry, pet: item.pet,
                    isDone: store.isDone(item.entry),
                    isPast: item.entry.time < now,
                    isLast: index == list.count - 1
                ) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) { store.toggle(item.entry) }
                }
            }
            if nowIndex == list.count { nowMarker }
        }
    }

    private var nowMarker: some View {
        HStack(spacing: 8) {
            Text("NOW")
                .font(.rounded(.caption2, weight: .heavy))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Palette.ember))
            Text(TimeOfDay.now.formatted)
                .font(.rounded(.caption, weight: .bold))
                .foregroundStyle(Palette.ember)
            Rectangle().fill(Palette.ember).frame(height: 1.5)
        }
        .padding(.vertical, 8)
    }
}

struct TodayRow: View {
    var entry: TimelineEntry
    var pet: Pet
    var isDone: Bool
    var isPast: Bool
    var isLast: Bool
    var toggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .trailing, spacing: 0) {
                Text(entry.time.formatted)
                    .font(.rounded(.subheadline, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(isDone ? Palette.inkTertiary : Palette.ink)
            }
            .frame(width: 68, alignment: .trailing)
            .padding(.top, 20)

            VStack(spacing: 0) {
                Circle()
                    .fill(isDone ? Palette.success : entry.color)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().strokeBorder(Palette.canvas, lineWidth: 2))
                    .padding(.top, 24)
                Rectangle()
                    .fill(Palette.hairline)
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
                    .opacity(isLast ? 0 : 1)
            }

            Button(action: toggle) {
                HStack(spacing: 12) {
                    IconBadge(symbol: entry.symbol, color: isDone ? Palette.inkTertiary : entry.color, size: 40)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(entry.title)
                            .font(.rounded(.headline, weight: .bold))
                            .foregroundStyle(isDone ? Palette.inkTertiary : Palette.ink)
                            .strikethrough(isDone, color: Palette.inkTertiary)
                        HStack(spacing: 6) {
                            PetAvatar(pet: pet, size: 18, ring: false)
                            Text([pet.displayName, entry.detail].filter { !$0.isEmpty }.joined(separator: " · "))
                                .font(.rounded(.caption, weight: .medium))
                                .foregroundStyle(Palette.inkSecondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 26, weight: .medium))
                        .foregroundStyle(isDone ? Palette.success : (isPast ? Palette.warning : Palette.hairline))
                        .symbolEffect(.bounce, value: isDone)
                }
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Palette.surface)
                        .shadow(color: .black.opacity(isDone ? 0.02 : 0.05), radius: 10, y: 4)
                )
                .opacity(isDone ? 0.75 : 1)
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel(Text("\(entry.title) for \(pet.displayName) at \(entry.time.formatted)"))
            .accessibilityValue(isDone ? Text("Done") : Text("Not done"))
            .accessibilityHint(isDone ? Text("Double-tap to mark as not done") : Text("Double-tap to mark as done"))
            .padding(.vertical, 5)
            .sensoryFeedback(.success, trigger: isDone) { _, new in new }
        }
    }
}

import SwiftUI

struct TodayView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        if store.todayEntries.isEmpty {
            EmptyJournalState(
                title: "No check-ins yet today.\nPause, and note how you start.",
                subtitle: "Press ⌘N or click the Menu Bar sun icon anytime to log a quick moment without leaving your work.",
                action: { store.openNewCheckIn() }
            )
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    moodStrip
                    EntryTimeline(
                        entries: store.sortedTodayEntries,
                        showsActions: true,
                        onEdit: { store.openEdit($0) },
                        onDelete: { store.deleteTodayEntry($0.id) }
                    )
                }
                .frame(maxWidth: 680)
                .padding(.horizontal, 32)
                .padding(.top, 28)
                .padding(.bottom, 48)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var moodStrip: some View {
        let entries = store.sortedTodayEntries
        let counts = Dictionary(grouping: entries, by: \.mood).mapValues(\.count)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(entries.count) check-in\(entries.count == 1 ? "" : "s") today")
                    .fontWeight(.semibold)
                Spacer()
                Text("Today's mood distribution")
            }
            .font(.system(size: 12))
            .foregroundStyle(palette.textSecondary)

            GeometryReader { geo in
                HStack(spacing: 1) {
                    ForEach(Mood.allCases.filter { counts[$0] != nil }) { mood in
                        let width = geo.size.width * CGFloat(counts[mood] ?? 0) / CGFloat(max(entries.count, 1))
                        Rectangle()
                            .fill(mood.color)
                            .frame(width: max(width, 2))
                            .help("\(mood.label): \(counts[mood] ?? 0)")
                    }
                }
            }
            .frame(height: 10)
            .background(palette.surfaceSubtle)
            .clipShape(Capsule())
        }
        .padding(16)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.cardBorder, lineWidth: 0.5))
    }
}

import SwiftUI

struct HistoryView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette
    @FocusState private var searchFocused: Bool

    var body: some View {
        @Bindable var store = store
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(palette.textTertiary)
                    TextField("Search notes… (⌘K)", text: $store.searchQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12.5))
                        .focused($searchFocused)
                }
                .padding(.horizontal, 10)
                .frame(height: 28)
                .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 7))
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(palette.cardBorder, lineWidth: 0.5))
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 10)

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 2) {
                        if store.filteredHistoryDays.isEmpty {
                            Text("No matching days found.")
                                .font(.system(size: 12.5))
                                .foregroundStyle(palette.textTertiary)
                                .padding(20)
                        } else {
                            ForEach(groupedMonths, id: \.month) { group in
                                Text(group.month)
                                    .font(.system(size: 11.5, weight: .semibold))
                                    .foregroundStyle(palette.textTertiary)
                                    .padding(.horizontal, 10)
                                    .padding(.top, 8)
                                    .padding(.bottom, 6)
                                ForEach(group.days) { day in
                                    historyRow(day)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 16)
                }
            }
            .frame(width: 270)
            .background(palette.window)
            .overlay(alignment: .trailing) {
                Rectangle().fill(palette.divider).frame(width: 0.5)
            }

            ScrollView {
                if let day = store.selectedHistoryDay {
                    historyDetail(day)
                } else {
                    Text("Select a day to view its notes and timeline.")
                        .font(.system(size: 13.5))
                        .foregroundStyle(palette.textTertiary)
                        .padding(40)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            if store.selectedHistoryID == nil {
                store.selectedHistoryID = store.filteredHistoryDays.first?.id
            }
        }
        .onChange(of: store.destination) { _, destination in
            if destination == .history {
                searchFocused = true
            }
        }
        .background {
            Button("") { searchFocused = true }
                .keyboardShortcut("k", modifiers: .command)
                .opacity(0)
        }
    }

    private var groupedMonths: [(month: String, days: [JournalDay])] {
        var groups: [(String, [JournalDay])] = []
        for day in store.filteredHistoryDays {
            if groups.last?.0 == day.monthLabel {
                groups[groups.count - 1].1.append(day)
            } else {
                groups.append((day.monthLabel, [day]))
            }
        }
        return groups
    }

    private func historyRow(_ day: JournalDay) -> some View {
        let active = store.selectedHistoryDay?.id == day.id
        return Button {
            store.selectedHistoryID = day.id
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline) {
                    Text(day.shortTitle)
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(palette.textPrimary)
                    Spacer()
                    Text("\(day.entries.count) check-in\(day.entries.count == 1 ? "" : "s")")
                        .font(.system(size: 11))
                        .foregroundStyle(palette.textTertiary)
                }
                Text(day.entries.first?.text ?? "")
                    .font(.system(size: 12))
                    .foregroundStyle(palette.textSecondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(active ? palette.surfaceSelected : .clear, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func historyDetail(_ day: JournalDay) -> some View {
        let entries = day.entries.sorted { $0.timestamp < $1.timestamp }
        let last = entries.last?.minutesFromMidnight ?? 0
        let segments = MoodTimeline.segments(from: entries, fallbackEndMin: last + 25)
        let startH = (segments.first?.startMin ?? 0) / 60
        let endH = Int(ceil(Double(segments.last?.endMin ?? 0) / 60.0))

        return VStack(alignment: .leading, spacing: 0) {
            Text(day.dateLabel)
                .font(.system(size: 26, weight: .regular, design: .serif))
                .foregroundStyle(palette.textPrimary)
                .padding(.bottom, 18)

            if !segments.isEmpty {
                MoodMapCard(
                    segments: segments,
                    startHour: startH,
                    endHour: max(startH, endH)
                )
                .padding(.bottom, 26)
            }

            EntryTimeline(entries: entries)
        }
        .padding(.horizontal, 32)
        .padding(.top, 28)
        .padding(.bottom, 44)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

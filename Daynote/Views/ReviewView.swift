import SwiftUI

struct ReviewView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        if store.todayEntries.isEmpty {
            EmptyJournalState(
                title: "Your day as a mood map,\nhour by hour.",
                subtitle: "Log a check-in to start drawing today's timeline and see how your moods shift across the day.",
                action: { store.openNewCheckIn() }
            )
        } else {
            let entries = store.sortedTodayEntries
            let nowMinutes = Calendar.current.component(.hour, from: Date()) * 60 + Calendar.current.component(.minute, from: Date())
            let fallback = min(store.settings.dayEnd * 60, nowMinutes)
            let segments = MoodTimeline.segments(from: entries, fallbackEndMin: fallback)
            let minH = max(6, min(store.settings.dayStart, (segments.first?.startMin ?? 0) / 60))
            let maxH = min(23, max(store.settings.dayEnd, Int(ceil(Double(segments.last?.endMin ?? 0) / 60.0))))
            let total = max(segments.reduce(0) { $0 + max(1, $1.endMin - $1.startMin) }, 1)
            let shares = Mood.allCases.compactMap { mood -> (Mood, Int)? in
                let minutes = segments.filter { $0.mood == mood }.reduce(0) { $0 + max(1, $1.endMin - $1.startMin) }
                guard minutes > 0 else { return nil }
                return (mood, Int((Double(minutes) / Double(total) * 100).rounded()))
            }
            .sorted { $0.1 > $1.1 }

            ScrollView {
                HStack(alignment: .top, spacing: 28) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Your day as a mood map,\nhour by hour")
                            .font(.system(size: 28, weight: .regular, design: .serif))
                            .foregroundStyle(palette.textPrimary)
                            .padding(.bottom, 6)
                        Text("Live map generated from today's check-ins.")
                            .font(.system(size: 13))
                            .foregroundStyle(palette.textSecondary)
                            .padding(.bottom, 22)

                        MoodMapCard(
                            segments: segments,
                            startHour: minH,
                            endHour: max(minH, maxH),
                            captionLeading: "Today, \(DaynoteFormat.compactDay.string(from: store.todayDate))",
                            captionTrailing: "Hover any bar for details"
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    VStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Mood share")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.textSecondary)
                            ForEach(shares, id: \.0) { mood, pct in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(mood.label)
                                        Spacer()
                                        Text("\(pct)%")
                                            .foregroundStyle(palette.textSecondary)
                                            .monospacedDigit()
                                    }
                                    .font(.system(size: 12))
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(palette.surfaceSubtle)
                                            Capsule()
                                                .fill(mood.color)
                                                .frame(width: geo.size.width * CGFloat(pct) / 100)
                                        }
                                    }
                                    .frame(height: 6)
                                }
                            }
                        }
                        .padding(16)
                        .background(palette.surface, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.cardBorder, lineWidth: 0.5))

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Day summary")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palette.textSecondary)
                            Text("Active span: \(DaynoteFormat.hourLabel(minH))–\(DaynoteFormat.hourLabel(maxH))")
                            Text("Check-ins: \(entries.count)")
                        }
                        .font(.system(size: 12.5))
                        .foregroundStyle(palette.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(palette.surface, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.cardBorder, lineWidth: 0.5))
                    }
                    .frame(width: 240)
                }
                .padding(.horizontal, 32)
                .padding(.top, 28)
                .padding(.bottom, 44)
            }
        }
    }
}

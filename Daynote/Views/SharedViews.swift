import SwiftUI

struct EmptyJournalState: View {
    @Environment(\.palette) private var palette
    var title: String
    var subtitle: String
    var action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(.system(size: 26, weight: .regular, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(palette.textPrimary)
                .frame(maxWidth: 440)
                .padding(.bottom, 10)
            Text(subtitle)
                .font(.system(size: 13.5))
                .multilineTextAlignment(.center)
                .foregroundStyle(palette.textSecondary)
                .frame(maxWidth: 380)
                .padding(.bottom, 28)
            Button(action: action) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .semibold))
                    Text("Check in")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(palette.textPrimary)
                .padding(.horizontal, 22)
                .frame(height: 40)
                .background(palette.pill, in: Capsule())
                .overlay(Capsule().stroke(palette.pillBorder, lineWidth: 0.5))
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(28)
    }
}

struct EntryTimeline: View {
    @Environment(\.palette) private var palette
    var entries: [CheckIn]
    var showsActions: Bool = false
    var onEdit: ((CheckIn) -> Void)?
    var onDelete: ((CheckIn) -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                EntryRow(
                    entry: entry,
                    isLast: index == entries.count - 1,
                    showsActions: showsActions,
                    onEdit: onEdit,
                    onDelete: onDelete
                )
            }
        }
    }
}

private struct EntryRow: View {
    @Environment(\.palette) private var palette
    var entry: CheckIn
    var isLast: Bool
    var showsActions: Bool
    var onEdit: ((CheckIn) -> Void)?
    var onDelete: ((CheckIn) -> Void)?
    @State private var hovering = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(entry.timeLabel)
                .font(.system(size: 12.5).monospacedDigit())
                .foregroundStyle(palette.textTertiary)
                .frame(width: 58, alignment: .leading)
                .padding(.top, 2)

            VStack(spacing: 0) {
                Circle()
                    .fill(entry.mood.color)
                    .frame(width: 9, height: 9)
                    .padding(.top, 5)
                if !isLast {
                    Rectangle()
                        .fill(palette.divider)
                        .frame(width: 1)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 20)

            VStack(alignment: .leading, spacing: 6) {
                Text(entry.text)
                    .font(.system(size: 14.5))
                    .foregroundStyle(palette.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    HStack(spacing: 5) {
                        Circle().fill(entry.mood.color).frame(width: 7, height: 7)
                        Text(entry.mood.label)
                    }
                    .font(.system(size: 11.5))
                    .foregroundStyle(palette.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(palette.surfaceSubtle, in: Capsule())

                    Spacer()
                    if showsActions {
                        HStack(spacing: 4) {
                            Button("Edit") { onEdit?(entry) }
                            Button("Delete") { onDelete?(entry) }
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5))
                        .foregroundStyle(palette.textTertiary)
                        .opacity(hovering ? 1 : 0)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(hovering ? palette.surfaceHover : .clear, in: RoundedRectangle(cornerRadius: 10))
        .onHover { hovering = $0 }
    }
}

struct MoodMapCard: View {
    @Environment(\.palette) private var palette
    var segments: [MoodSegment]
    var startHour: Int
    var endHour: Int
    var captionLeading: String?
    var captionTrailing: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if captionLeading != nil || captionTrailing != nil {
                HStack {
                    if let captionLeading {
                        Text(captionLeading)
                    }
                    Spacer()
                    if let captionTrailing {
                        Text(captionTrailing)
                            .font(.system(size: 11.5))
                            .foregroundStyle(palette.textTertiary)
                    }
                }
                .font(.system(size: 12.5))
                .foregroundStyle(palette.textSecondary)
            }

            VStack(spacing: 14) {
                ForEach(startHour...endHour, id: \.self) { hour in
                    HourRow(hour: hour, segments: segments)
                }
            }
        }
        .padding(20)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.cardBorder, lineWidth: 0.5))
    }
}

private struct HourRow: View {
    @Environment(\.palette) private var palette
    var hour: Int
    var segments: [MoodSegment]

    var body: some View {
        HStack(spacing: 12) {
            Text(DaynoteFormat.hourLabel(hour))
                .font(.system(size: 12).monospacedDigit())
                .foregroundStyle(palette.textTertiary)
                .frame(width: 44, alignment: .leading)

            GeometryReader { geo in
                let hourStart = hour * 60
                let hourEnd = hourStart + 60
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(palette.divider)
                        .frame(height: 1)
                    ForEach([0.25, 0.5, 0.75], id: \.self) { tick in
                        Rectangle()
                            .fill(palette.divider)
                            .frame(width: 1, height: 5)
                            .offset(x: geo.size.width * tick)
                    }
                    ForEach(segments.filter { $0.endMin > hourStart && $0.startMin < hourEnd }) { segment in
                        let clampedStart = max(segment.startMin, hourStart)
                        let clampedEnd = min(segment.endMin, hourEnd)
                        let left = CGFloat(clampedStart - hourStart) / 60 * geo.size.width
                        let width = max(6, CGFloat(clampedEnd - clampedStart) / 60 * geo.size.width)
                        Capsule()
                            .fill(segment.mood.color)
                            .frame(width: width, height: 8)
                            .offset(x: left)
                            .help("\(DaynoteFormat.minutesLabel(segment.startMin))–\(DaynoteFormat.minutesLabel(segment.endMin)) · \(segment.mood.label) — \(segment.note)")
                        if segment.startMin >= hourStart && segment.startMin < hourEnd {
                            Circle()
                                .fill(segment.mood.color)
                                .frame(width: 10, height: 10)
                                .overlay(Circle().stroke(palette.surface, lineWidth: 2))
                                .offset(x: left - 5)
                        }
                    }
                }
            }
            .frame(height: 10)
        }
    }
}

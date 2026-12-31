import SwiftUI

struct MoodFace: View {
    var mood: Mood
    var size: CGFloat = 24

    var body: some View {
        Canvas { context, canvasSize in
            let scale = canvasSize.width / 24
            let stroke = StrokeStyle(lineWidth: 1.8 * scale, lineCap: .round, lineJoin: .round)
            let circle = Path(ellipseIn: CGRect(x: 2.5 * scale, y: 2.5 * scale, width: 19 * scale, height: 19 * scale))
            context.stroke(circle, with: .foreground, style: stroke)

            switch mood {
            case .rough:
                strokePath(context, scale: scale, style: stroke) { path in
                    path.move(to: CGPoint(x: 8.5, y: 16.5))
                    path.addCurve(to: CGPoint(x: 12, y: 14.3), control1: CGPoint(x: 9.5, y: 15), control2: CGPoint(x: 10.7, y: 14.3))
                    path.addCurve(to: CGPoint(x: 15.5, y: 16.5), control1: CGPoint(x: 13.3, y: 14.3), control2: CGPoint(x: 14.5, y: 15))
                    path.move(to: CGPoint(x: 8.5, y: 9.5))
                    path.addLine(to: CGPoint(x: 10.5, y: 10.5))
                    path.move(to: CGPoint(x: 15.5, y: 9.5))
                    path.addLine(to: CGPoint(x: 13.5, y: 10.5))
                }
            case .low:
                strokePath(context, scale: scale, style: stroke) { path in
                    path.move(to: CGPoint(x: 8.5, y: 15.8))
                    path.addCurve(to: CGPoint(x: 12, y: 14.3), control1: CGPoint(x: 9.5, y: 14.8), control2: CGPoint(x: 10.7, y: 14.3))
                    path.addCurve(to: CGPoint(x: 15.5, y: 15.8), control1: CGPoint(x: 13.3, y: 14.3), control2: CGPoint(x: 14.5, y: 14.8))
                }
                dots(context, scale: scale, y: 10)
            case .okay:
                strokePath(context, scale: scale, style: stroke) { path in
                    path.move(to: CGPoint(x: 8.5, y: 15))
                    path.addLine(to: CGPoint(x: 15.5, y: 15))
                }
                dots(context, scale: scale, y: 10)
            case .good:
                strokePath(context, scale: scale, style: stroke) { path in
                    path.move(to: CGPoint(x: 8.5, y: 14.3))
                    path.addCurve(to: CGPoint(x: 12, y: 16.1), control1: CGPoint(x: 9.5, y: 15.5), control2: CGPoint(x: 10.7, y: 16.1))
                    path.addCurve(to: CGPoint(x: 15.5, y: 14.3), control1: CGPoint(x: 13.3, y: 16.1), control2: CGPoint(x: 14.5, y: 15.5))
                }
                dots(context, scale: scale, y: 10)
            case .great:
                var mouth = Path()
                mouth.move(to: CGPoint(x: 8 * scale, y: 13.8 * scale))
                mouth.addCurve(
                    to: CGPoint(x: 16 * scale, y: 13.8 * scale),
                    control1: CGPoint(x: 8.9 * scale, y: 16 * scale),
                    control2: CGPoint(x: 15.1 * scale, y: 16 * scale)
                )
                mouth.closeSubpath()
                context.stroke(mouth, with: .foreground, style: stroke)
                dots(context, scale: scale, y: 9.5)
            }
        }
        .frame(width: size, height: size)
        .foregroundStyle(.primary)
    }

    private func strokePath(_ context: GraphicsContext, scale: CGFloat, style: StrokeStyle, builder: (inout Path) -> Void) {
        var path = Path()
        builder(&path)
        context.stroke(path.applying(CGAffineTransform(scaleX: scale, y: scale)), with: .foreground, style: style)
    }

    private func dots(_ context: GraphicsContext, scale: CGFloat, y: CGFloat) {
        for x in [9.0, 15.0] {
            let rect = CGRect(x: (x - 0.7) * scale, y: (y - 0.7) * scale, width: 1.4 * scale, height: 1.4 * scale)
            context.fill(Path(ellipseIn: rect), with: .foreground)
        }
    }
}

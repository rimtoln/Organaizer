import SwiftUI

struct GoldenFab: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppTheme.darkBg)
                .frame(width: 60, height: 60)
                .background(AppTheme.goldGradient)
                .clipShape(Circle())
                .overlay(Circle().stroke(AppTheme.goldBright.opacity(0.6), lineWidth: 2))
                .shadow(color: AppTheme.goldPrimary.opacity(0.5), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

struct ScreenHeader: View {
    let title: String
    let subtitle: String
    let badge: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(badge)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.goldPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(AppTheme.goldPrimary.opacity(0.18))
                .overlay(Capsule().stroke(AppTheme.goldPrimary.opacity(0.4)))
                .clipShape(Capsule())
            Text(title)
                .font(.title.bold())
                .foregroundStyle(AppTheme.dashboardText)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AppTheme.dashboardMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

struct DashboardScaffold<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.dashboardBg)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppTheme.dashboardBorder.opacity(0.5), lineWidth: 1)
        )
    }
}

struct DashboardPanel<Content: View>: View {
    let title: String?
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.goldPrimary)
            }
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.dashboardCell)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.dashboardBorder, lineWidth: 1))
    }
}

struct ChartSliceData: Identifiable {
    let id = UUID()
    let value: Double
    let color: Color
}

struct DonutChartView: View {
    let slices: [ChartSliceData]
    var size: CGFloat = 72
    var centerLabel: String?
    var lineWidth: CGFloat = 10

    var body: some View {
        ZStack {
            Canvas { ctx, sz in
                let total = max(slices.map(\.value).reduce(0, +), 1)
                var start = -90.0
                let rect = CGRect(x: lineWidth / 2, y: lineWidth / 2, width: sz.width - lineWidth, height: sz.height - lineWidth)
                for slice in slices {
                    let sweep = 360 * (slice.value / total)
                    var path = Path()
                    path.addArc(center: CGPoint(x: sz.width / 2, y: sz.height / 2), radius: min(rect.width, rect.height) / 2, startAngle: .degrees(start), endAngle: .degrees(start + sweep), clockwise: false)
                    ctx.stroke(path, with: .color(slice.color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                    start += sweep
                }
            }
            .frame(width: size, height: size)
            if let centerLabel {
                Text(centerLabel)
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.dashboardText)
            }
        }
    }
}

struct VerticalBarChartView: View {
    let values: [Double]
    let labels: [String]
    var maxHeight: CGFloat = 72

    var body: some View {
        let maxV = max(values.max() ?? 1, 0.01)
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(Array(values.enumerated()), id: \.offset) { i, v in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppTheme.accentGreen)
                        .frame(height: max(4, maxHeight * CGFloat(v / maxV)))
                    Text(labels[safe: i] ?? "")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.dashboardMuted)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: maxHeight + 20)
    }
}

struct PieChartView: View {
    let slices: [ChartSliceData]
    var size: CGFloat = 100

    var body: some View {
        Canvas { ctx, sz in
            let total = max(slices.map(\.value).reduce(0, +), 1)
            var start = -90.0
            let center = CGPoint(x: sz.width / 2, y: sz.height / 2)
            let radius = min(sz.width, sz.height) / 2
            for slice in slices {
                let sweep = 360 * (slice.value / total)
                var path = Path()
                path.move(to: center)
                path.addArc(center: center, radius: radius, startAngle: .degrees(start), endAngle: .degrees(start + sweep), clockwise: false)
                path.closeSubpath()
                ctx.fill(path, with: .color(slice.color))
                start += sweep
            }
        }
        .frame(width: size, height: size)
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

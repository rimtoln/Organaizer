import SwiftUI

enum AppTheme {
    static let goldPrimary = Color(red: 0.831, green: 0.686, blue: 0.216)
    static let goldBright = Color(red: 1.0, green: 0.898, blue: 0.4)
    static let goldDark = Color(red: 0.604, green: 0.482, blue: 0.184)
    static let darkBg = Color(red: 0.071, green: 0.063, blue: 0.047)
    static let darkSurface = Color(red: 0.118, green: 0.102, blue: 0.078)
    static let dashboardBg = Color(red: 0.102, green: 0.086, blue: 0.063)
    static let dashboardCell = Color(red: 0.145, green: 0.125, blue: 0.094)
    static let dashboardBorder = Color(red: 0.361, green: 0.302, blue: 0.180)
    static let dashboardText = Color(red: 0.961, green: 0.902, blue: 0.784)
    static let dashboardMuted = Color(red: 0.620, green: 0.545, blue: 0.416)
    static let accentGreen = Color(red: 0.420, green: 0.769, blue: 0.541)
    static let accentPink = Color(red: 0.878, green: 0.478, blue: 0.541)
    static let accentRed = Color(red: 0.812, green: 0.400, blue: 0.475)
    static let habitEmpty = Color(red: 0.239, green: 0.208, blue: 0.157)
    static let donutTrack = Color(red: 0.910, green: 0.875, blue: 0.831)

    static var screenGradient: LinearGradient {
        LinearGradient(
            colors: [dashboardBg, darkBg, Color(red: 0.039, green: 0.035, blue: 0.031)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var goldGradient: LinearGradient {
        LinearGradient(colors: [goldBright, goldPrimary, goldDark], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct GoldBackground<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            AppTheme.screenGradient.ignoresSafeArea()
            content()
        }
    }
}

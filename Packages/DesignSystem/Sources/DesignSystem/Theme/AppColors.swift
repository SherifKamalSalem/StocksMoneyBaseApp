import SwiftUI

public enum AppColors {
    public static let primary = Color(hex: "1B365D")
    public static let primaryLight = Color(hex: "2D5A8E")
    public static let primaryDark = Color(hex: "0F1F38")

    public static let accent = Color(hex: "D4A574")
    public static let accentLight = Color(hex: "E8C9A6")

    // Backgrounds — adaptive for dark mode
    public static let background = Color(light: "F7F5F2", dark: "1C1C1E")
    public static let backgroundSecondary = Color(light: "FFFFFF", dark: "2C2C2E")
    public static let backgroundCard = Color(light: "FFFFFF", dark: "2C2C2E")

    // Text — adaptive for dark mode
    public static let textPrimary = Color(light: "1A1A1A", dark: "F2F2F7")
    public static let textSecondary = Color(light: "6B6B6B", dark: "AEAEB2")
    public static let textTertiary = Color(light: "9A9A9A", dark: "636366")

    // Finance colors — same in both modes for clarity
    public static let gain = Color(hex: "16A34A")
    public static let loss = Color(hex: "DC2626")

    // Status
    public static let success = Color(hex: "4CAF50")
    public static let error = Color(hex: "E53935")
    public static let warning = Color(hex: "FF9800")

    // Utility — adaptive
    public static let divider = Color(light: "E0E0E0", dark: "3A3A3C")
    public static let shadow = Color.black.opacity(0.08)

    public static func changeColor(for percent: Double) -> Color {
        if percent > 0 { return AppColors.gain }
        if percent < 0 { return AppColors.loss }
        return AppColors.textSecondary
    }
}

// MARK: - Color Hex Initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    /// Creates a color that adapts between light and dark mode
    init(light: String, dark: String) {
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(Color(hex: dark))
                : UIColor(Color(hex: light))
        })
    }
}

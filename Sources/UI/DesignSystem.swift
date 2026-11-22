import SwiftUI

struct AstroDesign {
    static let goldPrimary = Color(hex: "#e8a33d") ?? Color.orange
    static let warmWhite = Color(hex: "#fdf6e3") ?? Color.white
    static let cardBorder = Color(hex: "#d4a373") ?? Color.gray.opacity(0.3)
    static let textPrimary = Color(hex: "#2d2d2d") ?? Color.black
    static let textSecondary = Color(hex: "#6b6b6b") ?? Color.gray

    static let smallCornerRadius: CGFloat = 12
    static let mediumCornerRadius: CGFloat = 16
    static let largeCornerRadius: CGFloat = 24
}

extension Color {
    init?(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard hex.count == 6 else { return nil }
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

struct AstroCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .background(AstroDesign.warmWhite)
            .cornerRadius(AstroDesign.mediumCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: AstroDesign.mediumCornerRadius)
                    .stroke(AstroDesign.cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

struct AstroButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(AstroDesign.goldPrimary)
                .cornerRadius(AstroDesign.mediumCornerRadius)
        }
    }
}

struct InfoPill: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(AstroDesign.textSecondary)
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AstroDesign.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
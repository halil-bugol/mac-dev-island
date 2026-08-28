import SwiftUI

struct LiquidLakeBackground: View {
    let isExpanded: Bool
    let hasBanner: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color.black)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white.opacity(0.08), lineWidth: 1)
            }
    }

    private var cornerRadius: CGFloat {
        if isExpanded { return 34 }
        if hasBanner { return 29 }
        return 19
    }
}

import SwiftUI

struct LakeIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(.white.opacity(configuration.isPressed ? 0.18 : 0.08), in: Circle())
    }
}

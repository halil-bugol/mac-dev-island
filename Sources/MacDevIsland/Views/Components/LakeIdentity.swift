import SwiftUI

struct LakeIdentity: View {
    var body: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.12))
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 1) {
                Text("MacDevIsland")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                Text("mdi developer island")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.58))
            }
        }
    }
}

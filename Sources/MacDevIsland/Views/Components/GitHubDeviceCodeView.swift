import SwiftUI

struct GitHubDeviceCodeView: View {
    let userCode: String
    let verificationURL: URL
    let restart: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text(userCode)
                .font(.system(size: 30, weight: .heavy, design: .monospaced))
                .textSelection(.enabled)
            Text("Enter this code in the browser window")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
            HStack(spacing: 10) {
                Link(destination: verificationURL) {
                    Label("Open Browser", systemImage: "safari")
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .bold, design: .rounded))

                Button(action: restart) {
                    Label("New Code", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .bold, design: .rounded))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 170)
        .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

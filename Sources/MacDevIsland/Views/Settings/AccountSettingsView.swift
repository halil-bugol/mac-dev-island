import SwiftUI

struct AccountSettingsView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsHeader(title: "Accounts", subtitle: "Connect services once, then let the island surface what matters.")

            SettingsPanel {
                VStack(spacing: 14) {
                    HStack(spacing: 14) {
                        Image(systemName: "bell.badge")
                            .font(.system(size: 24, weight: .bold))
                            .frame(width: 44, height: 44)
                            .background(.white.opacity(0.08), in: Circle())

                        VStack(alignment: .leading, spacing: 4) {
                            Text("GitHub")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                            Text(githubSubtitle)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.56))
                                .lineLimit(2)
                        }

                        Spacer()

                        Button(action: githubAction) {
                            Label(githubButtonTitle, systemImage: githubButtonIcon)
                        }
                        .buttonStyle(SettingsPrimaryButtonStyle())
                    }

                    if case .waitingForBrowser(let userCode, let verificationURL) = state.githubAuthState {
                        GitHubDeviceCodeView(userCode: userCode, verificationURL: verificationURL) {
                            state.connectGitHub()
                        }
                    }

                    HStack(spacing: 10) {
                        Button {
                            state.loadGitHubDemoNotifications()
                        } label: {
                            Label("Load Demo Notifications", systemImage: "wand.and.stars")
                        }
                        .buttonStyle(SettingsSecondaryButtonStyle())

                        Button {
                            state.clearGitHubDemoNotifications()
                        } label: {
                            Label("Clear Demo", systemImage: "xmark")
                        }
                        .buttonStyle(SettingsSecondaryButtonStyle())
                    }
                }
            }

            Spacer()
        }
    }

    private var githubSubtitle: String {
        switch state.githubAuthState {
        case .signedIn:
            return "Connected. \(state.githubNotifications.count) unread notifications."
        case .missingClientID:
            return "Official OAuth app is not configured in this build yet."
        case .waitingForBrowser(let code, _):
            return "Enter code \(code) in the browser window."
        case .polling:
            return "Waiting for GitHub authorization."
        case .failed(let message):
            return message
        case .signedOut:
            return "Open GitHub in the browser and authorize MacDevIsland."
        }
    }

    private var githubButtonTitle: String {
        state.githubAuthState == .signedIn ? "Disconnect" : "Connect GitHub"
    }

    private var githubButtonIcon: String {
        state.githubAuthState == .signedIn ? "rectangle.portrait.and.arrow.right" : "safari"
    }

    private func githubAction() {
        if state.githubAuthState == .signedIn {
            state.disconnectGitHub()
        } else {
            state.connectGitHub()
        }
    }
}

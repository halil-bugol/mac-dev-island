import AppKit
import SwiftUI

struct SetupSettingsView: View {
    @ObservedObject var state: IslandState
    @State private var customGitHubClientID = ""
    @State private var transferPassphrase = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsHeader(title: "Setup", subtitle: "Manage portable configuration, local setup, and future plugin installation.")

            SettingsPanel {
                VStack(alignment: .leading, spacing: 10) {
                    setupRow(icon: "lock.doc", title: "Locked Config", subtitle: state.configurationURL.path)
                    SecureField("Transfer passphrase", text: $transferPassphrase)
                        .textFieldStyle(.roundedBorder)
                        .foregroundStyle(.primary)
                    HStack(spacing: 10) {
                        Button(action: exportConfig) {
                            Label("Export", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(SettingsSecondaryButtonStyle())

                        Button(action: importConfig) {
                            Label("Import", systemImage: "square.and.arrow.down")
                        }
                        .buttonStyle(SettingsSecondaryButtonStyle())
                    }
                }
            }

            SettingsPanel {
                VStack(alignment: .leading, spacing: 10) {
                    setupRow(icon: "key", title: "GitHub OAuth App", subtitle: githubOAuthSubtitle)
                    HStack(spacing: 10) {
                        TextField("Custom OAuth Client ID", text: $customGitHubClientID)
                            .textFieldStyle(.roundedBorder)
                            .foregroundStyle(.primary)
                        Button(action: saveGitHubClientID) {
                            Label("Save", systemImage: "checkmark")
                        }
                        .buttonStyle(SettingsSecondaryButtonStyle())
                    }
                }
            }

            SettingsPanel {
                setupRow(icon: "puzzlepiece.extension", title: "Plugin SDK", subtitle: "Next step: plugin manifests, permission prompts, install and update flows from Control Center.")
            }

            if let message = state.configurationMessage {
                Text(message)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.56))
            }

            Spacer()
        }
        .onAppear {
            customGitHubClientID = state.configuration.github.customOAuthClientID
        }
    }


    private var githubOAuthSubtitle: String {
        if GitHubOAuthConfig.hasOfficialClientID {
            return "Using the official MacDevIsland OAuth app. Add a custom client ID only for self-hosted builds."
        }
        return "Official OAuth client ID is not set yet. Add a custom client ID for local testing."
    }

    private func setupRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .frame(width: 34, height: 34)
                .background(.white.opacity(0.08), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.52))
                    .lineLimit(2)
            }
            Spacer()
        }
    }

    private func saveGitHubClientID() {
        state.updateGitHubOAuthClientID(customGitHubClientID)
    }

    private func exportConfig() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "macdevisland.mdi-config"
        panel.allowedContentTypes = [.init(filenameExtension: "mdi-config")!]
        if panel.runModal() == .OK, let url = panel.url {
            state.exportConfiguration(to: url, passphrase: transferPassphrase)
        }
    }

    private func importConfig() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.init(filenameExtension: "mdi-config")!]
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            state.importConfiguration(from: url, passphrase: transferPassphrase)
            customGitHubClientID = state.configuration.github.customOAuthClientID
        }
    }
}

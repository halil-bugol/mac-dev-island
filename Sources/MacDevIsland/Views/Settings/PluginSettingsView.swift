import SwiftUI

struct PluginSettingsView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SettingsHeader(title: "Plugins", subtitle: "Enable modules here; the island stays small and only shows active surfaces.")

            VStack(spacing: 10) {
                ForEach(MDIPlugin.builtIns) { plugin in
                    pluginRow(plugin)
                }
            }

            Spacer()
        }
    }

    private func pluginRow(_ plugin: MDIPlugin) -> some View {
        SettingsPanel {
            HStack(spacing: 13) {
                Image(systemName: plugin.icon)
                    .font(.system(size: 18, weight: .bold))
                    .frame(width: 34, height: 34)
                    .background(.white.opacity(0.08), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(plugin.title)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                    Text(plugin.subtitle)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.52))
                        .lineLimit(1)
                }
                Spacer()
                if let mode = plugin.mode {
                    Toggle("", isOn: Binding(
                        get: { state.isPluginEnabled(mode) },
                        set: { state.setPluginEnabled($0, for: mode) }
                    ))
                    .labelsHidden()
                }
            }
        }
    }
}

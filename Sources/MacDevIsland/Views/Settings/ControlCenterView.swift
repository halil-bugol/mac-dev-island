import SwiftUI

struct ControlCenterView: View {
    @ObservedObject var state: IslandState

    var body: some View {
        TabView {
            AccountSettingsView(state: state)
                .tabItem {
                    Label("Account", systemImage: "person.crop.circle")
                }

            PluginSettingsView(state: state)
                .tabItem {
                    Label("Plugins", systemImage: "puzzlepiece.extension")
                }

            SetupSettingsView(state: state)
                .tabItem {
                    Label("Setup", systemImage: "gearshape")
                }
        }
        .padding(22)
        .frame(minWidth: 680, minHeight: 460)
        .background(Color.black)
        .foregroundStyle(.white)
    }
}

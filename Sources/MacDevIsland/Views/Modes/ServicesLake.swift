import SwiftUI

struct ServicesLake: View {
    @ObservedObject var state: IslandState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle("Local Services")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(state.localServices) { service in
                    ServicePanel(service: service)
                }
            }
            Spacer()
        }
    }
}

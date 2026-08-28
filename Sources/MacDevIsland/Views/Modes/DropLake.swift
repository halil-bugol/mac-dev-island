import SwiftUI
import UniformTypeIdentifiers

struct DropLake: View {
    @ObservedObject var state: IslandState

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 10) {
                Image(systemName: "tray.and.arrow.down")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Drop files for dev actions")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                Text("Capture paths, then open a terminal command against them.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.58))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 1, dash: [6, 7]))
                    .foregroundStyle(.white.opacity(0.22))
            }
            .onDrop(of: [UTType.fileURL.identifier], isTargeted: nil) { providers in
                handleDrop(providers)
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionTitle("Recent Drops")
                if state.droppedItems.isEmpty {
                    EmptyState(icon: "doc.badge.plus", text: "No files yet")
                } else {
                    ForEach(state.droppedItems, id: \.self) { item in
                        ActionButton(icon: "doc", title: URL(fileURLWithPath: item).lastPathComponent, subtitle: item) {
                            Shell.openTerminal(command: "ls -la \(item.shellQuoted)")
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
    }

    func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                let path: String?
                if let data = item as? Data, let url = URL(dataRepresentation: data, relativeTo: nil) {
                    path = url.path
                } else if let url = item as? URL {
                    path = url.path
                } else {
                    path = nil
                }

                if let path {
                    Task { @MainActor in
                        state.registerDroppedFile(path)
                    }
                }
            }
        }
        return true
    }
}

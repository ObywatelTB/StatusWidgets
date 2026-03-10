import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var diskSpace = DiskSpaceInfo.current()

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 6) {
                Image(systemName: "dollarsign.circle")
                    .font(.system(size: 36))
                    .foregroundStyle(.blue)
                Text("Status Widgets")
                    .font(.title2.bold())
                Text("Track AI spending and system info on your desktop.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)

            // Instructions
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    instructionRow(step: "1", text: "Long press the widget in Notification Center (Fn+N)")
                    instructionRow(step: "2", text: "Tap \"Edit Widget\"")
                    instructionRow(step: "3", text: "Enter your API keys and custom names")
                    instructionRow(step: "4", text: "The widget fetches spending data every 15 minutes")
                }
                .padding(8)
            } label: {
                Label("Setup", systemImage: "gear")
            }

            // API notes
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    apiNote(provider: "OpenRouter", note: "Works with any API key. Returns key label + monthly spend.")
                    Divider()
                    apiNote(provider: "OpenAI", note: "Uses billing API. May require admin-level key.")
                    Divider()
                    apiNote(provider: "Anthropic", note: "Requires admin key (sk-ant-admin-...).")
                }
                .padding(8)
            } label: {
                Label("API Key Requirements", systemImage: "key")
            }

            // Disk
            GroupBox {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(formatGB(diskSpace.freeGB)) free")
                            .font(.title3.bold())
                            .foregroundStyle(diskColor)
                        Text("of \(formatGB(diskSpace.totalGB)) total (\(String(format: "%.1f%%", diskSpace.usagePercent)) used)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    ProgressView(value: Double(diskSpace.usedBytes), total: Double(diskSpace.totalBytes))
                        .tint(diskColor)
                        .frame(width: 120)
                }
                .padding(8)
            } label: {
                Label("Disk Space", systemImage: "internaldrive")
            }

            Button {
                diskSpace = DiskSpaceInfo.current()
                WidgetCenter.shared.reloadAllTimelines()
            } label: {
                Label("Refresh Widget", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)

            Spacer()
        }
        .padding(24)
        .frame(width: 440, height: 560)
    }

    private func instructionRow(step: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(step)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .frame(width: 20, height: 20)
                .background(.blue.opacity(0.15))
                .clipShape(Circle())
            Text(text)
                .font(.callout)
        }
    }

    private func apiNote(provider: String, note: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(provider)
                .font(.subheadline.bold())
            Text(note)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var diskColor: Color {
        let pct = diskSpace.usagePercent
        if pct > 90 { return .red }
        if pct > 75 { return .orange }
        return .blue
    }

    private func formatGB(_ gb: Double) -> String {
        if gb < 10 {
            return String(format: "%.1f GB", gb)
        }
        return String(format: "%.0f GB", gb)
    }
}

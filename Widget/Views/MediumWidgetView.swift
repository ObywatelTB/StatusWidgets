import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: StatusWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            // Header
            HStack {
                Text("AI Spending")
                    .font(.system(size: 14, weight: .bold))
                Spacer()
                Text(entry.date, style: .time)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }

            // Provider rows
            ForEach(entry.providers) { usage in
                ProviderRowView(usage: usage)
            }

            Spacer(minLength: 0)

            // Compact disk space
            HStack(spacing: 6) {
                Image(systemName: "internaldrive")
                    .font(.system(size: 10))
                    .foregroundStyle(diskColor)

                Text("\(formatGB(entry.diskSpace.freeGB)) free / \(formatGB(entry.diskSpace.totalGB)) total")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var diskColor: Color {
        let pct = entry.diskSpace.usagePercent
        if pct > 90 { return .red }
        if pct > 75 { return .orange }
        return .secondary
    }

    private func formatGB(_ gb: Double) -> String {
        if gb < 10 {
            return String(format: "%.1f GB", gb)
        }
        return String(format: "%.0f GB", gb)
    }
}

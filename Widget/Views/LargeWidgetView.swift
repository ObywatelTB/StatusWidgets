import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let entry: StatusWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Image(systemName: "dollarsign.circle")
                    .font(.system(size: 16, weight: .bold))
                Text("AI Spending")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Text("this month")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            // Total
            let total = entry.providers.compactMap(\.amount).reduce(0, +)
            Text(String(format: "$%.2f", total))
                .font(.system(size: 28, weight: .bold, design: .monospaced))

            Divider()

            // Per-provider breakdown
            ForEach(entry.providers) { usage in
                ProviderRowView(usage: usage)
            }

            Divider()

            // Disk space
            DiskSpaceBarView(diskSpace: entry.diskSpace)

            Spacer(minLength: 0)

            Text(entry.date, style: .relative)
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

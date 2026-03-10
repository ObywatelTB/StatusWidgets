import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: StatusWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("AI Spending")
                .font(.system(size: 12, weight: .bold))

            ForEach(entry.providers.prefix(3)) { usage in
                ProviderRowView(usage: usage, compact: true)
            }

            Spacer(minLength: 0)

            DiskSpaceCompactView(diskSpace: entry.diskSpace)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

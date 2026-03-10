import WidgetKit
import SwiftUI

struct StatusWidget: Widget {
    let kind: String = "StatusWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: StatusWidgetConfigurationIntent.self,
            provider: StatusTimelineProvider()
        ) { entry in
            StatusWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("AI & System Status")
        .description("Monitor AI provider status, usage costs, and disk space.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct StatusWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: StatusWidgetEntry

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                SmallWidgetView(entry: entry)
            case .systemMedium:
                MediumWidgetView(entry: entry)
            case .systemLarge:
                LargeWidgetView(entry: entry)
            default:
                MediumWidgetView(entry: entry)
            }
        }
        .widgetURL(URL(string: "statuswidgets://settings"))
    }
}

#Preview(as: .systemSmall) {
    StatusWidget()
} timeline: {
    StatusWidgetEntry.preview
}

#Preview(as: .systemMedium) {
    StatusWidget()
} timeline: {
    StatusWidgetEntry.preview
}

#Preview(as: .systemLarge) {
    StatusWidget()
} timeline: {
    StatusWidgetEntry.preview
}

import WidgetKit
import Foundation

struct StatusWidgetEntry: TimelineEntry {
    let date: Date
    let providers: [ProviderUsage]
    let diskSpace: DiskSpaceInfo
}

struct ProviderUsage: Identifiable {
    let id: String
    let provider: APIProvider
    let keyLabel: String       // key name / project label
    let amount: Double?        // USD spent this month
    let hasKey: Bool           // whether an API key was configured

    init(provider: APIProvider, keyLabel: String = "", amount: Double? = nil, hasKey: Bool = false) {
        self.id = provider.rawValue
        self.provider = provider
        self.keyLabel = keyLabel
        self.amount = amount
        self.hasKey = hasKey
    }
}

extension StatusWidgetEntry {
    static var placeholder: StatusWidgetEntry {
        StatusWidgetEntry(
            date: .now,
            providers: [
                ProviderUsage(provider: .anthropic, keyLabel: "production", amount: 47.82, hasKey: true),
                ProviderUsage(provider: .openAI, keyLabel: "dev-project", amount: 23.15, hasKey: true),
                ProviderUsage(provider: .openRouter, keyLabel: "default", amount: 5.60, hasKey: true),
            ],
            diskSpace: DiskSpaceInfo(totalBytes: 500_000_000_000, freeBytes: 200_000_000_000, usedBytes: 300_000_000_000)
        )
    }

    static var preview: StatusWidgetEntry {
        StatusWidgetEntry(
            date: .now,
            providers: [
                ProviderUsage(provider: .anthropic, keyLabel: "production", amount: 47.82, hasKey: true),
                ProviderUsage(provider: .openAI, keyLabel: "dev-project", amount: 23.15, hasKey: true),
                ProviderUsage(provider: .openRouter, keyLabel: "default", amount: 5.60, hasKey: true),
            ],
            diskSpace: DiskSpaceInfo.current()
        )
    }
}

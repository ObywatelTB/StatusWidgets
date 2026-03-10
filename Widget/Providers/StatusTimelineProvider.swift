import WidgetKit

struct StatusTimelineProvider: AppIntentTimelineProvider {

    func placeholder(in context: Context) -> StatusWidgetEntry {
        .placeholder
    }

    func snapshot(for configuration: StatusWidgetConfigurationIntent, in context: Context) async -> StatusWidgetEntry {
        if context.isPreview {
            return .preview
        }
        return await fetchEntry(configuration: configuration)
    }

    func timeline(for configuration: StatusWidgetConfigurationIntent, in context: Context) async -> Timeline<StatusWidgetEntry> {
        let entry = await fetchEntry(configuration: configuration)
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: entry.date)!
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }

    private func fetchEntry(configuration: StatusWidgetConfigurationIntent) async -> StatusWidgetEntry {
        let usageService = UsageService()
        var providers: [ProviderUsage] = []

        await withTaskGroup(of: ProviderUsage.self) { group in
            for provider in APIProvider.allCases {
                let key = configuration.apiKey(for: provider)
                let userLabel = configuration.label(for: provider)

                group.addTask {
                    guard let apiKey = key, !apiKey.isEmpty else {
                        return ProviderUsage(provider: provider, keyLabel: provider.displayName, hasKey: false)
                    }

                    let result = await usageService.fetchUsage(for: provider, apiKey: apiKey)
                    // Use API-returned label if available, otherwise user's custom label
                    let label = result.fetchedLabel ?? userLabel
                    return ProviderUsage(provider: provider, keyLabel: label, amount: result.amount, hasKey: true)
                }
            }

            for await result in group {
                providers.append(result)
            }
        }

        // Sort: Anthropic, OpenAI, OpenRouter
        providers.sort { $0.provider.displayName < $1.provider.displayName }

        let disk = DiskSpaceInfo.current()
        return StatusWidgetEntry(date: .now, providers: providers, diskSpace: disk)
    }
}

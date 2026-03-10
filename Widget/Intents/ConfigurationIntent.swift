import AppIntents
import WidgetKit

struct StatusWidgetConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Configure Status Widget"
    static var description: IntentDescription = "Configure API keys to show usage costs."

    @Parameter(title: "Anthropic Key Name", default: "Anthropic")
    var anthropicLabel: String?

    @Parameter(title: "Anthropic API Key")
    var anthropicKey: String?

    @Parameter(title: "OpenAI Key Name", default: "OpenAI")
    var openAILabel: String?

    @Parameter(title: "OpenAI API Key")
    var openAIKey: String?

    @Parameter(title: "OpenRouter Key Name", default: "OpenRouter")
    var openRouterLabel: String?

    @Parameter(title: "OpenRouter API Key")
    var openRouterKey: String?

    init() {}

    func apiKey(for provider: APIProvider) -> String? {
        switch provider {
        case .anthropic: return anthropicKey
        case .openAI: return openAIKey
        case .openRouter: return openRouterKey
        }
    }

    func label(for provider: APIProvider) -> String {
        switch provider {
        case .anthropic: return anthropicLabel ?? "Anthropic"
        case .openAI: return openAILabel ?? "OpenAI"
        case .openRouter: return openRouterLabel ?? "OpenRouter"
        }
    }
}

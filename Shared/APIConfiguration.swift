import Foundation

/// Central configuration for API keys and endpoints.
/// Keys are stored in UserDefaults with an app group so the widget extension can access them.
enum APIProvider: String, CaseIterable, Identifiable, Codable {
    case anthropic
    case openAI
    case openRouter

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .anthropic: return "Anthropic"
        case .openAI: return "OpenAI"
        case .openRouter: return "OpenRouter"
        }
    }

    var iconName: String {
        switch self {
        case .anthropic: return "brain.head.profile"
        case .openAI: return "sparkles"
        case .openRouter: return "network"
        }
    }

    var statusURL: URL? {
        switch self {
        case .anthropic:
            return URL(string: "https://status.anthropic.com/api/v2/status.json")
        case .openAI:
            return URL(string: "https://status.openai.com/api/v2/status.json")
        case .openRouter:
            return URL(string: "https://openrouter.ai/api/v1/models")
        }
    }

    var color: String {
        switch self {
        case .anthropic: return "AnthropicColor"
        case .openAI: return "OpenAIColor"
        case .openRouter: return "OpenRouterColor"
        }
    }
}

struct APIConfiguration {
    private static let suiteName = "group.com.tobiaszbajek.StatusWidgets"

    static var shared: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    static func apiKey(for provider: APIProvider) -> String? {
        shared.string(forKey: "apiKey_\(provider.rawValue)")
    }

    static func setAPIKey(_ key: String?, for provider: APIProvider) {
        shared.set(key, forKey: "apiKey_\(provider.rawValue)")
    }
}

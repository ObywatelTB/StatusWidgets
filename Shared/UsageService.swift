import Foundation

/// Fetches billing/usage data from AI provider APIs.
actor UsageService {

    struct KeyUsage {
        let amount: Double?
        let fetchedLabel: String?  // label returned by the API (e.g. OpenRouter key name)
        let error: String?
    }

    // MARK: - Public

    func fetchUsage(for provider: APIProvider, apiKey: String) async -> KeyUsage {
        switch provider {
        case .openRouter: return await fetchOpenRouterUsage(apiKey: apiKey)
        case .openAI: return await fetchOpenAIUsage(apiKey: apiKey)
        case .anthropic: return await fetchAnthropicUsage(apiKey: apiKey)
        }
    }

    // MARK: - OpenRouter
    // GET https://openrouter.ai/api/v1/key
    // Returns: { "data": { "label": "my-key", "usage": { "monthly": 5.60 }, ... } }

    private struct OpenRouterKeyResponse: Decodable {
        let data: OpenRouterData

        struct OpenRouterData: Decodable {
            let label: String?
            let limit: Double?
            let limit_remaining: Double?
            let usage: OpenRouterUsage?
        }

        struct OpenRouterUsage: Decodable {
            let total: Double?
            let daily: Double?
            let weekly: Double?
            let monthly: Double?
        }
    }

    private func fetchOpenRouterUsage(apiKey: String) async -> KeyUsage {
        guard let url = URL(string: "https://openrouter.ai/api/v1/key") else {
            return KeyUsage(amount: nil, fetchedLabel: nil, error: "Invalid URL")
        }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                return KeyUsage(amount: nil, fetchedLabel: nil, error: "HTTP \(code)")
            }

            let decoded = try JSONDecoder().decode(OpenRouterKeyResponse.self, from: data)
            let amount = decoded.data.usage?.monthly ?? decoded.data.usage?.total
            return KeyUsage(amount: amount, fetchedLabel: decoded.data.label, error: nil)
        } catch {
            return KeyUsage(amount: nil, fetchedLabel: nil, error: error.localizedDescription)
        }
    }

    // MARK: - OpenAI

    private struct OpenAIUsageResponse: Decodable {
        let total_usage: Double?  // in cents
    }

    private func fetchOpenAIUsage(apiKey: String) async -> KeyUsage {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let startDate = formatter.string(from: startOfMonth)
        let endDate = formatter.string(from: now)

        // Try endpoints in order
        for path in [
            "https://api.openai.com/v1/usage?start_date=\(startDate)&end_date=\(endDate)",
            "https://api.openai.com/v1/dashboard/billing/usage?start_date=\(startDate)&end_date=\(endDate)"
        ] {
            guard let url = URL(string: path) else { continue }

            var request = URLRequest(url: url)
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { continue }

                let decoded = try JSONDecoder().decode(OpenAIUsageResponse.self, from: data)
                if let totalCents = decoded.total_usage {
                    return KeyUsage(amount: totalCents / 100.0, fetchedLabel: nil, error: nil)
                }
            } catch {
                continue
            }
        }

        return KeyUsage(amount: nil, fetchedLabel: nil, error: "Could not fetch usage")
    }

    // MARK: - Anthropic

    private struct AnthropicCostReport: Decodable {
        let data: [CostBucket]?

        struct CostBucket: Decodable {
            let results: [CostEntry]?
        }

        struct CostEntry: Decodable {
            let amount: String?
            let currency: String?
        }
    }

    private func fetchAnthropicUsage(apiKey: String) async -> KeyUsage {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        let startTime = formatter.string(from: startOfMonth)
        let endTime = formatter.string(from: now)

        let urlString = "https://api.anthropic.com/v1/organizations/cost_report?starting_at=\(startTime)&ending_at=\(endTime)&bucket_width=1d"
        guard let url = URL(string: urlString) else {
            return KeyUsage(amount: nil, fetchedLabel: nil, error: "Invalid URL")
        }

        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2024-10-01", forHTTPHeaderField: "anthropic-version")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                return KeyUsage(amount: nil, fetchedLabel: nil, error: "HTTP \(code) — needs admin key")
            }

            let decoded = try JSONDecoder().decode(AnthropicCostReport.self, from: data)
            guard let buckets = decoded.data else {
                return KeyUsage(amount: nil, fetchedLabel: nil, error: "No data")
            }

            var total: Double = 0
            for bucket in buckets {
                for entry in bucket.results ?? [] {
                    if let amountStr = entry.amount, let amount = Double(amountStr) {
                        total += amount
                    }
                }
            }

            return KeyUsage(amount: total, fetchedLabel: nil, error: nil)
        } catch {
            return KeyUsage(amount: nil, fetchedLabel: nil, error: error.localizedDescription)
        }
    }
}

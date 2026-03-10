import SwiftUI

struct ProviderRowView: View {
    let usage: ProviderUsage
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: usage.provider.iconName)
                .font(.system(size: compact ? 11 : 13, weight: .semibold))
                .foregroundStyle(providerColor)
                .frame(width: compact ? 14 : 16)

            VStack(alignment: .leading, spacing: 1) {
                Text(usage.provider.displayName)
                    .font(.system(size: compact ? 11 : 12, weight: .semibold))
                    .lineLimit(1)

                if !compact {
                    Text(usage.keyLabel)
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if usage.hasKey {
                if let amount = usage.amount {
                    Text(formatCurrency(amount))
                        .font(.system(size: compact ? 12 : 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(.primary)
                } else {
                    Text("—")
                        .font(.system(size: compact ? 12 : 14, weight: .medium))
                        .foregroundStyle(.tertiary)
                }
            } else {
                Text("no key")
                    .font(.system(size: compact ? 9 : 10))
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private var providerColor: Color {
        switch usage.provider {
        case .anthropic: return .orange
        case .openAI: return .green
        case .openRouter: return .blue
        }
    }

    private func formatCurrency(_ amount: Double) -> String {
        if amount >= 100 {
            return String(format: "$%.0f", amount)
        }
        return String(format: "$%.2f", amount)
    }
}

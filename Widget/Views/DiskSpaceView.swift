import SwiftUI

struct DiskSpaceBarView: View {
    let diskSpace: DiskSpaceInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "internaldrive")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text("Disk Space")
                    .font(.system(size: 13, weight: .medium))

                Spacer()

                Text("\(formatGB(diskSpace.freeGB)) free")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.quaternary)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(barColor)
                        .frame(width: geometry.size.width * usageRatio)
                }
            }
            .frame(height: 8)

            HStack {
                Text("\(formatGB(diskSpace.usedGB)) used")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
                Spacer()
                Text("\(formatGB(diskSpace.totalGB)) total")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private var usageRatio: CGFloat {
        guard diskSpace.totalBytes > 0 else { return 0 }
        return min(CGFloat(diskSpace.usedBytes) / CGFloat(diskSpace.totalBytes), 1.0)
    }

    private var barColor: Color {
        let pct = diskSpace.usagePercent
        if pct > 90 { return .red }
        if pct > 75 { return .orange }
        return .blue
    }

    private func formatGB(_ gb: Double) -> String {
        if gb < 10 {
            return String(format: "%.1f GB", gb)
        }
        return String(format: "%.0f GB", gb)
    }
}

struct DiskSpaceCompactView: View {
    let diskSpace: DiskSpaceInfo

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "internaldrive")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(diskColor)

            VStack(alignment: .leading, spacing: 2) {
                Text("\(formatGB(diskSpace.freeGB)) free")
                    .font(.system(size: 13, weight: .medium))
                Text("of \(formatGB(diskSpace.totalGB))")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var diskColor: Color {
        let pct = diskSpace.usagePercent
        if pct > 90 { return .red }
        if pct > 75 { return .orange }
        return .blue
    }

    private func formatGB(_ gb: Double) -> String {
        if gb < 10 {
            return String(format: "%.1f GB", gb)
        }
        return String(format: "%.0f GB", gb)
    }
}

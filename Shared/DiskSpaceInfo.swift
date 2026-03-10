import Foundation

struct DiskSpaceInfo {
    let totalBytes: Int64
    let freeBytes: Int64
    let usedBytes: Int64

    var totalGB: Double { Double(totalBytes) / 1_073_741_824 }
    var freeGB: Double { Double(freeBytes) / 1_073_741_824 }
    var usedGB: Double { Double(usedBytes) / 1_073_741_824 }
    var usagePercent: Double { Double(usedBytes) / Double(totalBytes) * 100 }

    static func current() -> DiskSpaceInfo {
        let fileManager = FileManager.default
        let homeURL = fileManager.homeDirectoryForCurrentUser

        do {
            let values = try homeURL.resourceValues(forKeys: [
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityForImportantUsageKey
            ])

            let total = Int64(values.volumeTotalCapacity ?? 0)
            let free = values.volumeAvailableCapacityForImportantUsage ?? 0
            let used = total - free

            return DiskSpaceInfo(totalBytes: total, freeBytes: free, usedBytes: used)
        } catch {
            return DiskSpaceInfo(totalBytes: 0, freeBytes: 0, usedBytes: 0)
        }
    }
}

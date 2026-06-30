import Foundation

// Receives diary entries from the view's @Query and exposes computed sleep stats.
@MainActor
final class DashboardViewModel: ObservableObject {

    @Published private(set) var recentEntries: [DiaryEntry] = []
    @Published private(set) var hasSafetyFlag = false

    // Called by the view whenever @Query results change.
    func update(entries: [DiaryEntry]) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let intervalStart = calendar.date(byAdding: .day, value: -6, to: today) ?? today

        var seenWakeDays = Set<String>()
        recentEntries = entries.filter { entry in
            guard entry.outOfBedAt >= intervalStart,
                  entry.outOfBedAt < calendar.date(byAdding: .day, value: 1, to: today) ?? Date.distantFuture,
                  seenWakeDays.insert(entry.wakeDayKey).inserted else {
                return false
            }
            return true
        }

        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today

        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        fmt.timeZone = TimeZone.current

        // Deduplicate entries by wakeDayKey (keeping the latest entry) before checking safety flags
        var seenWakeDaysForSafety = Set<String>()
        let safetyDeduplicated = entries.filter {
            seenWakeDaysForSafety.insert($0.wakeDayKey).inserted
        }

        hasSafetyFlag = safetyDeduplicated.contains { entry in
            guard entry.feltUnsafeDueToSleepiness else { return false }
            guard let wakeDate = fmt.date(from: entry.wakeDayKey) else { return false }
            guard let safetyDate = calendar.date(byAdding: .day, value: -1, to: wakeDate) else { return false }
            return safetyDate >= sevenDaysAgo
        }

        let todayKey = fmt.string(from: Date())
        let hasLoggedToday = entries.contains { $0.wakeDayKey == todayKey }
        
        NotificationManager.shared.scheduleReminders(hasLoggedToday: hasLoggedToday)
    }

    // MARK: - Computed Stats

    var averageSleepEfficiencyPercent: Double? {
        let valid = recentEntries.filter { DiaryValidation.isValid(entry: $0) }
        guard !valid.isEmpty else { return nil }
        let total = valid.reduce(0.0) { sum, e in
            let tibMins = max(1, e.outOfBedAt.timeIntervalSince(e.bedEntryAt) / 60)
            let tstMins = tstMinutes(for: e)
            return sum + (tstMins / tibMins) * 100
        }
        return total / Double(valid.count)
    }

    var averageTSTMinutes: Double? {
        let valid = recentEntries.filter { DiaryValidation.isValid(entry: $0) }
        guard !valid.isEmpty else { return nil }
        let total = valid.reduce(0.0) { $0 + tstMinutes(for: $1) }
        return total / Double(valid.count)
    }

    var eligibleNightCount: Int {
        recentEntries.filter { DiaryValidation.isValid(entry: $0) }.count
    }

    // MARK: - Private Helpers

    private func tstMinutes(for entry: DiaryEntry) -> Double {
        let raw = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt) / 60
        let awake = Double(entry.sleepOnsetLatencyMinutes + entry.wakeAfterSleepOnsetMinutes)
        return max(0, raw - awake)
    }
}

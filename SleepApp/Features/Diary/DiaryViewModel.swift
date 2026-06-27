import Foundation
import Combine
import HealthKit

@MainActor
final class DiaryViewModel: ObservableObject {

    // MARK: - Form Fields

    @Published var bedEntryAt: Date
    @Published var lightsOutAt: Date
    @Published var finalAwakeningAt: Date
    @Published var outOfBedAt: Date
    @Published var sleepOnsetLatencyMinutes: Int = 15
    @Published var wakeAfterSleepOnsetMinutes: Int = 0
    @Published var awakeningCount: Int = 0
    @Published var sleepSatisfaction: Int = 5
    @Published var daytimeSleepiness: Int = 3
    @Published var feltUnsafeDueToSleepiness: Bool = false
    @Published var notes: String = ""

    // MARK: - UI State

    @Published var validationError: String? = nil
    @Published var saved: Bool = false
    @Published var isFetchingHealthData: Bool = false
    @Published var healthKitError: String? = nil

    private let storage: StorageService
    private let healthKit = HealthKitManager()
    private let existingEntry: DiaryEntry?

    var isEditMode: Bool { existingEntry != nil }

    init(storage: StorageService, existingEntry: DiaryEntry? = nil) {
        self.storage = storage
        self.existingEntry = existingEntry

        if let entry = existingEntry {
            bedEntryAt                   = entry.bedEntryAt
            lightsOutAt                  = entry.lightsOutAt
            finalAwakeningAt             = entry.finalAwakeningAt
            outOfBedAt                   = entry.outOfBedAt
            sleepOnsetLatencyMinutes     = entry.sleepOnsetLatencyMinutes
            wakeAfterSleepOnsetMinutes   = entry.wakeAfterSleepOnsetMinutes
            awakeningCount               = entry.awakeningCount ?? 0
            sleepSatisfaction            = entry.sleepSatisfaction
            daytimeSleepiness            = entry.daytimeSleepiness
            feltUnsafeDueToSleepiness    = entry.feltUnsafeDueToSleepiness
            notes                        = entry.notes
        } else {
            // Default to a typical overnight window (yesterday evening → this morning)
            let cal = Calendar.current
            let today = Date()
            let yesterday = cal.date(byAdding: .day, value: -1, to: today) ?? today

            bedEntryAt       = cal.date(bySettingHour: 22, minute: 0,  second: 0, of: yesterday) ?? yesterday
            lightsOutAt      = cal.date(bySettingHour: 22, minute: 30, second: 0, of: yesterday) ?? yesterday
            finalAwakeningAt = cal.date(bySettingHour: 6,  minute: 0,  second: 0, of: today)    ?? today
            outOfBedAt       = cal.date(bySettingHour: 6,  minute: 30, second: 0, of: today)    ?? today
        }
    }

    // MARK: - HealthKit Auto-fill

    func autofillFromHealthKit() async {
        guard healthKit.isHealthDataAvailable else {
            healthKitError = "Apple Health Sync Error"
            return
        }

        isFetchingHealthData = true
        healthKitError = nil
        defer { isFetchingHealthData = false }

        do {
            try await healthKit.requestAuthorization()

            let cal = Calendar.current
            let wakeDay = cal.startOfDay(for: outOfBedAt)
            guard
                let windowEnd   = cal.date(bySettingHour: 12, minute: 0, second: 0, of: wakeDay),
                let prevDay     = cal.date(byAdding: .day, value: -1, to: wakeDay),
                let windowStart = cal.date(bySettingHour: 12, minute: 0, second: 0, of: prevDay)
            else { return }

            let samples = try await healthKit.fetchSleepData(from: windowStart, to: windowEnd)

            guard !samples.isEmpty else {
                healthKitError = "No sleep data found in Apple Health for this night."
                return
            }

            parseSleepSamples(samples)
        } catch {
            healthKitError = "Apple Health Sync Error"
        }
    }

    private func parseSleepSamples(_ samples: [HKCategorySample]) {
        // Raw Int values for HKCategoryValueSleepAnalysis (iOS 16+, all available on iOS 17+)
        // 0 = inBed, 1 = asleepUnspecified, 2 = awake, 3 = asleepCore, 4 = asleepDeep, 5 = asleepREM
        let inBedRaw   = HKCategoryValueSleepAnalysis.inBed.rawValue
        let asleepRaws = Set([
            HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
            HKCategoryValueSleepAnalysis.asleepCore.rawValue,
            HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
            HKCategoryValueSleepAnalysis.asleepREM.rawValue,
        ])
        let awakeRaw = HKCategoryValueSleepAnalysis.awake.rawValue

        let inBed  = samples.filter { $0.value == inBedRaw }
        let asleep = samples.filter { asleepRaws.contains($0.value) }
        let awake  = samples.filter { $0.value == awakeRaw }

        // Prefer In Bed for the start. For the end, include Awake so a final
        // awakening recorded after the In Bed interval is not discarded.
        let startBoundary = inBed.isEmpty ? (asleep + awake) : inBed
        let endBoundary = (inBed + awake).isEmpty ? asleep : (inBed + awake)
        guard
            let earliest = startBoundary.min(by: { $0.startDate < $1.startDate }),
            let latest   = endBoundary.max(by: { $0.endDate < $1.endDate })
        else { return }

        bedEntryAt       = earliest.startDate
        lightsOutAt      = earliest.startDate
        finalAwakeningAt = latest.endDate
        outOfBedAt       = latest.endDate

        // Clear derived values before calculating them so incomplete HealthKit
        // data cannot leave values from a previous fetch in the form.
        sleepOnsetLatencyMinutes = 0
        wakeAfterSleepOnsetMinutes = 0

        // Sleep onset latency: time from first in-bed moment to first asleep moment
        if let firstAsleep = asleep.min(by: { $0.startDate < $1.startDate }) {
            let latencySeconds = firstAsleep.startDate.timeIntervalSince(earliest.startDate)
            sleepOnsetLatencyMinutes = max(0, Int(latencySeconds / 60))
        }

        // WASO: the union of awake time between first and last sleep. HealthKit
        // can return overlapping samples from multiple sources, so merge them
        // instead of counting the overlap more than once.
        if let firstSleepStart = asleep.min(by: { $0.startDate < $1.startDate })?.startDate,
           let lastSleepEnd    = asleep.max(by: { $0.endDate   < $1.endDate   })?.endDate {
            let middleAwake = awake.compactMap { sample -> DateInterval? in
                let start = max(sample.startDate, firstSleepStart)
                let end = min(sample.endDate, lastSleepEnd)
                return start < end ? DateInterval(start: start, end: end) : nil
            }
            .sorted { $0.start < $1.start }

            let mergedAwake = middleAwake.reduce(into: [DateInterval]()) { merged, interval in
                guard let last = merged.last, interval.start <= last.end else {
                    merged.append(interval)
                    return
                }
                merged[merged.count - 1] = DateInterval(
                    start: last.start,
                    end: max(last.end, interval.end)
                )
            }
            let totalAwakeSeconds = mergedAwake.reduce(0.0) { $0 + $1.duration }
            wakeAfterSleepOnsetMinutes = Int(totalAwakeSeconds / 60)
        }
    }

    // MARK: - Actions

    func save() {
        validationError = nil

        if let entry = existingEntry {
            guard isFormValid() else {
                validationError = String(localized: "Times are out of order, or the total awake time exceeds the sleep opportunity. Please review your entries.")
                return
            }
            entry.wakeDayKey                  = wakeDayKey(for: outOfBedAt)
            entry.bedEntryAt                  = bedEntryAt
            entry.lightsOutAt                 = lightsOutAt
            entry.finalAwakeningAt            = finalAwakeningAt
            entry.outOfBedAt                  = outOfBedAt
            entry.sleepOnsetLatencyMinutes    = sleepOnsetLatencyMinutes
            entry.wakeAfterSleepOnsetMinutes  = wakeAfterSleepOnsetMinutes
            entry.awakeningCount              = awakeningCount > 0 ? awakeningCount : nil
            entry.sleepSatisfaction           = sleepSatisfaction
            entry.daytimeSleepiness           = daytimeSleepiness
            entry.feltUnsafeDueToSleepiness   = feltUnsafeDueToSleepiness
            entry.notes                       = notes
            do {
                try storage.saveChanges()
                saved = true
            } catch {
                validationError = String(localized: "Save failed: \(error.localizedDescription)")
            }
        } else {
            let entry = DiaryEntry(
                wakeDayKey: wakeDayKey(for: outOfBedAt),
                entryTimeZoneIdentifier: TimeZone.current.identifier,
                bedEntryAt: bedEntryAt,
                lightsOutAt: lightsOutAt,
                finalAwakeningAt: finalAwakeningAt,
                outOfBedAt: outOfBedAt,
                sleepOnsetLatencyMinutes: sleepOnsetLatencyMinutes,
                wakeAfterSleepOnsetMinutes: wakeAfterSleepOnsetMinutes,
                awakeningCount: awakeningCount > 0 ? awakeningCount : nil,
                sleepSatisfaction: sleepSatisfaction,
                daytimeSleepiness: daytimeSleepiness,
                feltUnsafeDueToSleepiness: feltUnsafeDueToSleepiness,
                notes: notes
            )
            guard DiaryValidation.isValid(entry: entry) else {
                validationError = String(localized: "Times are out of order, or the total awake time exceeds the sleep opportunity. Please review your entries.")
                return
            }
            do {
                try storage.saveDiaryEntry(entry)
                saved = true
                NotificationManager.shared.scheduleReminders(hasLoggedToday: true)
            } catch {
                validationError = String(localized: "Save failed: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - Validation

    private func isFormValid() -> Bool {
        guard bedEntryAt <= lightsOutAt,
              lightsOutAt <= finalAwakeningAt,
              finalAwakeningAt <= outOfBedAt,
              sleepOnsetLatencyMinutes >= 0,
              wakeAfterSleepOnsetMinutes >= 0 else { return false }
        let opportunity = finalAwakeningAt.timeIntervalSince(lightsOutAt)
        let awake = Double((sleepOnsetLatencyMinutes + wakeAfterSleepOnsetMinutes) * 60)
        return awake <= opportunity
    }

    func resetForm(storage: StorageService) -> DiaryViewModel {
        DiaryViewModel(storage: storage)
    }

    // MARK: - Helpers

    private func wakeDayKey(for date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        fmt.timeZone = TimeZone.current
        return fmt.string(from: date)
    }
}

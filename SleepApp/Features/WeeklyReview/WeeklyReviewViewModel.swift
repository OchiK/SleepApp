import Foundation

// Runs CBTIEngine on a set of diary entries and holds the titration result.
// The view owns persistence of any resulting CompressionPlan / WeeklyReview
// via @Environment(\.modelContext) so this class stays free of SwiftData dependencies.
@MainActor
final class WeeklyReviewViewModel: ObservableObject {

    @Published private(set) var titrationResult: CBTIEngine.TitrationResult?
    @Published var isCalculating: Bool = false
    @Published var applied: Bool = false
    @Published private(set) var applyError: String?

    // Fixed wake time the user can adjust before accepting (minutes since midnight).
    @Published var fixedWakeMinuteOfDay: Int = 360  // default 06:00

    func calculate(
        entries: [DiaryEntry],
        currentWindowMinutes: Int,
        fixedWakeMinuteOfDay: Int,
        clinicalProfile: ClinicalProfile?
    ) {
        isCalculating = true
        defer { isCalculating = false }

        self.fixedWakeMinuteOfDay = fixedWakeMinuteOfDay
        titrationResult = CBTIEngine.calculateWeeklyTitration(
            entries: entries,
            currentWindowMinutes: currentWindowMinutes,
            clinicalProfile: clinicalProfile
        )
        applied = false
        applyError = nil
    }

    // Returns the objects the view should insert into the SwiftData context.
    func buildApplyPayload(
        priorWindowMinutes: Int,
        eligibleNightCount: Int
    ) -> (CompressionPlan, WeeklyReview)? {
        guard let result = titrationResult,
              result.action != .insufficientData else { return nil }

        let plan = CompressionPlan(
            fixedWakeMinuteOfDay: fixedWakeMinuteOfDay,
            windowMinutes: result.proposedWindowMinutes,
            statusRawValue: "active"
        )

        let now = Date()
        let review = WeeklyReview(
            intervalStart: Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now,
            intervalEnd: now,
            eligibleNightCount: eligibleNightCount,
            averageTSTMinutes: result.averageTST,
            averageSleepEfficiencyPercent: result.averageSE,
            priorWindowMinutes: priorWindowMinutes,
            proposedWindowMinutes: result.proposedWindowMinutes,
            minimumWindowMinutesApplied: result.minimumWindowMinutesApplied,
            actionRawValue: result.action.rawValue,
            reasonCodeRawValue: result.reasonCode,
            acceptedAt: now
        )

        return (plan, review)
    }

    func markApplied() {
        applied = true
        applyError = nil
    }

    func markApplyFailed(_ error: Error) {
        applied = false
        applyError = error.localizedDescription
    }

    // MARK: - Derived display helpers

    var canApply: Bool {
        guard let r = titrationResult else { return false }
        return r.action != .insufficientData && !applied
    }

    var wakeTimeLabel: String {
        String(format: "%02d:%02d", fixedWakeMinuteOfDay / 60, fixedWakeMinuteOfDay % 60)
    }

    var proposedBedtimeLabel: String {
        guard let r = titrationResult else { return "--:--" }
        var bed = fixedWakeMinuteOfDay - r.proposedWindowMinutes
        if bed < 0 { bed += 1440 }
        return String(format: "%02d:%02d", bed / 60, bed % 60)
    }
}

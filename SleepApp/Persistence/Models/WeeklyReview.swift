import Foundation
import SwiftData

@Model
final class WeeklyReview {
    @Attribute(.unique) var id: UUID
    var intervalStart: Date
    var intervalEnd: Date
    var eligibleNightCount: Int
    var averageTSTMinutes: Double
    var averageSleepEfficiencyPercent: Double
    var priorWindowMinutes: Int
    var proposedWindowMinutes: Int
    var minimumWindowMinutesApplied: Int
    var actionRawValue: String // expand, hold, compress, safetyHold
    var reasonCodeRawValue: String
    var acceptedAt: Date?
    
    init(
        id: UUID = UUID(),
        intervalStart: Date,
        intervalEnd: Date,
        eligibleNightCount: Int,
        averageTSTMinutes: Double,
        averageSleepEfficiencyPercent: Double,
        priorWindowMinutes: Int,
        proposedWindowMinutes: Int,
        minimumWindowMinutesApplied: Int,
        actionRawValue: String,
        reasonCodeRawValue: String,
        acceptedAt: Date? = nil
    ) {
        self.id = id
        self.intervalStart = intervalStart
        self.intervalEnd = intervalEnd
        self.eligibleNightCount = eligibleNightCount
        self.averageTSTMinutes = averageTSTMinutes
        self.averageSleepEfficiencyPercent = averageSleepEfficiencyPercent
        self.priorWindowMinutes = priorWindowMinutes
        self.proposedWindowMinutes = proposedWindowMinutes
        self.minimumWindowMinutesApplied = minimumWindowMinutesApplied
        self.actionRawValue = actionRawValue
        self.reasonCodeRawValue = reasonCodeRawValue
        self.acceptedAt = acceptedAt
    }
}

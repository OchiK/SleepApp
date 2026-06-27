import Foundation
import SwiftData

@Model
final class DiaryEntry {
    @Attribute(.unique) var id: UUID
    var wakeDayKey: String // YYYY-MM-DD
    var entryTimeZoneIdentifier: String
    var bedEntryAt: Date
    var lightsOutAt: Date
    var finalAwakeningAt: Date
    var outOfBedAt: Date
    var sleepOnsetLatencyMinutes: Int
    var wakeAfterSleepOnsetMinutes: Int
    var awakeningCount: Int?
    var firstMorningPhoneUseAt: Date?
    var morningPhoneUseMinutes: Int?
    var sleepSatisfaction: Int
    var daytimeSleepiness: Int
    var feltUnsafeDueToSleepiness: Bool
    var notes: String
    var sourceRawValue: String
    
    init(
        id: UUID = UUID(),
        wakeDayKey: String,
        entryTimeZoneIdentifier: String,
        bedEntryAt: Date,
        lightsOutAt: Date,
        finalAwakeningAt: Date,
        outOfBedAt: Date,
        sleepOnsetLatencyMinutes: Int,
        wakeAfterSleepOnsetMinutes: Int,
        awakeningCount: Int? = nil,
        firstMorningPhoneUseAt: Date? = nil,
        morningPhoneUseMinutes: Int? = nil,
        sleepSatisfaction: Int,
        daytimeSleepiness: Int,
        feltUnsafeDueToSleepiness: Bool = false,
        notes: String = "",
        sourceRawValue: String = "manual"
    ) {
        self.id = id
        self.wakeDayKey = wakeDayKey
        self.entryTimeZoneIdentifier = entryTimeZoneIdentifier
        self.bedEntryAt = bedEntryAt
        self.lightsOutAt = lightsOutAt
        self.finalAwakeningAt = finalAwakeningAt
        self.outOfBedAt = outOfBedAt
        self.sleepOnsetLatencyMinutes = sleepOnsetLatencyMinutes
        self.wakeAfterSleepOnsetMinutes = wakeAfterSleepOnsetMinutes
        self.awakeningCount = awakeningCount
        self.firstMorningPhoneUseAt = firstMorningPhoneUseAt
        self.morningPhoneUseMinutes = morningPhoneUseMinutes
        self.sleepSatisfaction = sleepSatisfaction
        self.daytimeSleepiness = daytimeSleepiness
        self.feltUnsafeDueToSleepiness = feltUnsafeDueToSleepiness
        self.notes = notes
        self.sourceRawValue = sourceRawValue
    }
}

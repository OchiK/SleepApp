import Foundation
import SwiftData

@Model
final class CompressionPlan {
    @Attribute(.unique) var id: UUID
    var fixedWakeMinuteOfDay: Int // 0 to 1439, e.g. 240 for 04:00 AM
    var windowMinutes: Int // sleep opportunity limit, e.g. 390 for 6.5 hours
    var timeZoneIdentifier: String
    var effectiveFrom: Date
    var statusRawValue: String // proposed, active, superseded, paused
    
    init(
        id: UUID = UUID(),
        fixedWakeMinuteOfDay: Int,
        windowMinutes: Int,
        timeZoneIdentifier: String = TimeZone.current.identifier,
        effectiveFrom: Date = Date(),
        statusRawValue: String = "proposed"
    ) {
        self.id = id
        self.fixedWakeMinuteOfDay = fixedWakeMinuteOfDay
        self.windowMinutes = windowMinutes
        self.timeZoneIdentifier = timeZoneIdentifier
        self.effectiveFrom = effectiveFrom
        self.statusRawValue = statusRawValue
    }
}

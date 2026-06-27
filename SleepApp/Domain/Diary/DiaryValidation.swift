import Foundation

enum DiaryValidation {
    
    static func isValid(entry: DiaryEntry) -> Bool {
        // Chronology checks
        guard entry.bedEntryAt <= entry.lightsOutAt else { return false }
        guard entry.lightsOutAt <= entry.finalAwakeningAt else { return false }
        guard entry.finalAwakeningAt <= entry.outOfBedAt else { return false }
        
        // Range checks
        guard entry.sleepOnsetLatencyMinutes >= 0 else { return false }
        guard entry.wakeAfterSleepOnsetMinutes >= 0 else { return false }
        
        // Logical bounds: SOL + WASO shouldn't exceed total sleep opportunity
        let opportunitySeconds = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt)
        let awakeSeconds = Double((entry.sleepOnsetLatencyMinutes + entry.wakeAfterSleepOnsetMinutes) * 60)
        
        if awakeSeconds > opportunitySeconds {
            return false
        }
        
        return true
    }
}

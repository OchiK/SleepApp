import Foundation

enum CBTIEngine {
    
    enum TitrationAction: String {
        case expand
        case hold
        case compress
        case safetyHold
        case insufficientData
    }
    
    struct TitrationResult {
        let action: TitrationAction
        let proposedWindowMinutes: Int
        let minimumWindowMinutesApplied: Int
        let reasonCode: String
        let averageSE: Double
        let averageTST: Double
    }
    
    /// Calculates Titration based on CSD formulas and clinical rules
    static func calculateWeeklyTitration(
        entries: [DiaryEntry],
        currentWindowMinutes: Int,
        clinicalProfile: ClinicalProfile?
    ) -> TitrationResult {
        
        var seenWakeDays = Set<String>()
        let validEntries = entries.filter {
            DiaryValidation.isValid(entry: $0) && seenWakeDays.insert($0.wakeDayKey).inserted
        }
        let minWindowFloor = (clinicalProfile?.isHighOSARisk == true) ? 360 : 300
        
        // Deduplicate entries by wakeDayKey (keeping the latest entry) before checking for safety flags
        var seenWakeDaysForSafety = Set<String>()
        let safetyDeduplicated = entries.filter {
            seenWakeDaysForSafety.insert($0.wakeDayKey).inserted
        }
        let safetyTriggered = safetyDeduplicated.contains { $0.feltUnsafeDueToSleepiness }

        if clinicalProfile?.contraindicationsFlagged == true || safetyTriggered {
            let statistics = weeklyStatistics(for: validEntries)
            return TitrationResult(
                action: .safetyHold,
                proposedWindowMinutes: currentWindowMinutes,
                minimumWindowMinutesApplied: minWindowFloor,
                reasonCode: "safety_contraindication_or_sleepiness",
                averageSE: statistics.averageSE,
                averageTST: statistics.averageTST
            )
        }

        guard validEntries.count >= 4 else {
            return TitrationResult(
                action: .insufficientData,
                proposedWindowMinutes: currentWindowMinutes,
                minimumWindowMinutesApplied: minWindowFloor,
                reasonCode: "needs_4_nights",
                averageSE: 0,
                averageTST: 0
            )
        }
        
        var totalSE: Double = 0
        var totalTST: Double = 0
        for entry in validEntries {
            let tibSeconds = entry.outOfBedAt.timeIntervalSince(entry.bedEntryAt)
            let _ = entry.outOfBedAt.timeIntervalSince(entry.lightsOutAt)
            
            // TST (Total Sleep Time): (finalAwakeningAt - lightsOutAt) - SOL - WASO
            let rawSleepTime = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt)
            let tstSeconds = rawSleepTime - Double(entry.sleepOnsetLatencyMinutes * 60) - Double(entry.wakeAfterSleepOnsetMinutes * 60)
            let tstMinutes = max(0, tstSeconds / 60.0)
            
            let tibMinutes = max(1, tibSeconds / 60.0)
            let se = (tstMinutes / tibMinutes) * 100.0
            
            totalTST += tstMinutes
            totalSE += se
            
        }
        
        let avgSE = totalSE / Double(validEntries.count)
        let avgTST = totalTST / Double(validEntries.count)
        
        var proposed = currentWindowMinutes
        var action: TitrationAction = .hold
        var reasonCode = "se_between_85_90"
        
        if avgSE >= 90.0 {
            action = .expand
            proposed += 15
            reasonCode = "se_ge_90"
        } else if avgSE < 85.0 {
            action = .compress
            proposed -= 15
            reasonCode = "se_lt_85"
        }
        
        if proposed < minWindowFloor {
            proposed = minWindowFloor
            if action == .compress {
                reasonCode = "hit_minimum_floor"
            }
        }
        
        return TitrationResult(
            action: action,
            proposedWindowMinutes: proposed,
            minimumWindowMinutesApplied: minWindowFloor,
            reasonCode: reasonCode,
            averageSE: avgSE,
            averageTST: avgTST
        )
    }

    private static func weeklyStatistics(for entries: [DiaryEntry]) -> (averageSE: Double, averageTST: Double) {
        guard !entries.isEmpty else { return (0, 0) }

        let totals = entries.reduce(into: (se: 0.0, tst: 0.0)) { totals, entry in
            let tibMinutes = max(1, entry.outOfBedAt.timeIntervalSince(entry.bedEntryAt) / 60)
            let rawSleepMinutes = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt) / 60
            let awakeMinutes = Double(entry.sleepOnsetLatencyMinutes + entry.wakeAfterSleepOnsetMinutes)
            let tstMinutes = max(0, rawSleepMinutes - awakeMinutes)
            totals.se += (tstMinutes / tibMinutes) * 100
            totals.tst += tstMinutes
        }

        return (
            totals.se / Double(entries.count),
            totals.tst / Double(entries.count)
        )
    }
}

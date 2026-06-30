import Foundation
import SwiftData

@MainActor
final class StorageService {
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    
    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = modelContainer.mainContext
    }
    
    // MARK: - Diary Entry
    
    func saveDiaryEntry(_ entry: DiaryEntry) throws {
        modelContext.insert(entry)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    func saveChanges() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    func deleteDiaryEntry(_ entry: DiaryEntry) throws {
        modelContext.delete(entry)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
    
    func fetchWeeklyEntries(for date: Date) throws -> [DiaryEntry] {
        let descriptor = FetchDescriptor<DiaryEntry>(sortBy: [SortDescriptor(\.bedEntryAt, order: .reverse)])
        let allEntries = try modelContext.fetch(descriptor)
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let intervalStart = calendar.date(byAdding: .day, value: -6, to: dayStart) ?? dayStart
        let intervalEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? Date.distantFuture
        var seenWakeDays = Set<String>()

        return allEntries.filter { entry in
            entry.outOfBedAt >= intervalStart &&
            entry.outOfBedAt < intervalEnd &&
            seenWakeDays.insert(entry.wakeDayKey).inserted
        }
    }
    
    // MARK: - Clinical Profile
    
    func saveClinicalProfile(_ profile: ClinicalProfile) throws {
        modelContext.insert(profile)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    /// Completes onboarding in one transaction. Pass a non-nil `initialPlan` only
    /// for low-risk users; flagged users enter tracking-only mode with no active plan.
    func completeOnboarding(
        profile: ClinicalProfile,
        initialPlan: CompressionPlan?
    ) throws {
        do {
            let plans = try modelContext.fetch(FetchDescriptor<CompressionPlan>())
            modelContext.insert(profile)
            if let plan = initialPlan {
                if !plans.contains(where: { $0.statusRawValue == "active" }) {
                    modelContext.insert(plan)
                }
            } else {
                for plan in plans where plan.statusRawValue == "active" {
                    plan.statusRawValue = "superseded"
                }
            }
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    func clearCompressionPlans() throws {
        let descriptor = FetchDescriptor<CompressionPlan>()
        let plans = try modelContext.fetch(descriptor)
        for plan in plans {
            modelContext.delete(plan)
        }
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    /// Clears the safety profile and every schedule in one save so a failed reset
    /// cannot leave an active schedule without its safety profile.
    func resetSafetyAssessment() throws {
        do {
            let profiles = try modelContext.fetch(FetchDescriptor<ClinicalProfile>())
            let plans = try modelContext.fetch(FetchDescriptor<CompressionPlan>())
            profiles.forEach(modelContext.delete)
            plans.forEach(modelContext.delete)
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
    
    func fetchClinicalProfile() throws -> ClinicalProfile? {
        let descriptor = FetchDescriptor<ClinicalProfile>()
        return try modelContext.fetch(descriptor).first
    }
    
    func clearClinicalProfile() throws {
        let descriptor = FetchDescriptor<ClinicalProfile>()
        let profiles = try modelContext.fetch(descriptor)
        for profile in profiles {
            modelContext.delete(profile)
        }
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
    
    // MARK: - Export
    
    func exportDiaryCSV() -> Data {
        let descriptor = FetchDescriptor<DiaryEntry>(sortBy: [SortDescriptor(\.bedEntryAt, order: .forward)])
        let entries = (try? modelContext.fetch(descriptor)) ?? []
        
        var csvString = "Date,Bedtime,Lights Out,Final Awakening,Out of Bed,Time to Fall Asleep (min),Night Wakes (min),Awakenings,Sleep Efficiency,Satisfaction,Daytime Sleepiness (Previous Day),Felt Unsafe (Previous Day),Notes\n"
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        formatter.timeZone = TimeZone.current
        
        for entry in entries {
            let dateStr = entry.wakeDayKey
            let bedStr = formatter.string(from: entry.bedEntryAt)
            let lightsStr = formatter.string(from: entry.lightsOutAt)
            let wakeStr = formatter.string(from: entry.finalAwakeningAt)
            let outStr = formatter.string(from: entry.outOfBedAt)
            
            let tibMinutes = max(1, entry.outOfBedAt.timeIntervalSince(entry.bedEntryAt) / 60)
            let rawSleepMinutes = entry.finalAwakeningAt.timeIntervalSince(entry.lightsOutAt) / 60
            let awakeMinutes = Double(entry.sleepOnsetLatencyMinutes + entry.wakeAfterSleepOnsetMinutes)
            let tstMinutes = max(0, rawSleepMinutes - awakeMinutes)
            let se = (tstMinutes / tibMinutes) * 100
            
            let awakeningsStr = entry.awakeningCount != nil ? "\(entry.awakeningCount!)" : ""
            let unsafeStr = entry.feltUnsafeDueToSleepiness ? "Yes" : "No"
            
            let escapedNotes = entry.notes.replacingOccurrences(of: "\"", with: "\"\"")
            let notesField = "\"\(escapedNotes)\""
            
            let line = String(format: "%@,%@,%@,%@,%@,%d,%d,%@,%.1f%%,%d,%d,%@,%@\n",
                              dateStr, bedStr, lightsStr, wakeStr, outStr,
                              entry.sleepOnsetLatencyMinutes, entry.wakeAfterSleepOnsetMinutes,
                              awakeningsStr, se, entry.sleepSatisfaction, entry.daytimeSleepiness,
                              unsafeStr, notesField)
            csvString.append(line)
        }
        
        var data = Data([0xEF, 0xBB, 0xBF])
        if let stringData = csvString.data(using: .utf8) {
            data.append(stringData)
        }
        return data
    }
}

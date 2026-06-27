import Foundation
import SwiftData

@Model
final class ClinicalProfile {
    @Attribute(.unique) var id: UUID
    var stopSnoring: Bool?
    var stopTired: Bool?
    var stopObservedApnea: Bool?
    var stopHighBloodPressure: Bool?
    var bangBMIOver35: Bool?
    var bangAgeOver50: Bool?
    var bangNeckOver40Cm: Bool?
    var bangSexAssignedMale: Bool?
    
    var hasBipolarOrManiaRisk: Bool
    var hasSeizureDisorder: Bool
    var hasFallRisk: Bool
    var hasUnstableCardiopulmonaryCondition: Bool
    
    var completedAt: Date?
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        stopSnoring: Bool? = nil,
        stopTired: Bool? = nil,
        stopObservedApnea: Bool? = nil,
        stopHighBloodPressure: Bool? = nil,
        bangBMIOver35: Bool? = nil,
        bangAgeOver50: Bool? = nil,
        bangNeckOver40Cm: Bool? = nil,
        bangSexAssignedMale: Bool? = nil,
        hasBipolarOrManiaRisk: Bool = false,
        hasSeizureDisorder: Bool = false,
        hasFallRisk: Bool = false,
        hasUnstableCardiopulmonaryCondition: Bool = false,
        completedAt: Date? = nil,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.stopSnoring = stopSnoring
        self.stopTired = stopTired
        self.stopObservedApnea = stopObservedApnea
        self.stopHighBloodPressure = stopHighBloodPressure
        self.bangBMIOver35 = bangBMIOver35
        self.bangAgeOver50 = bangAgeOver50
        self.bangNeckOver40Cm = bangNeckOver40Cm
        self.bangSexAssignedMale = bangSexAssignedMale
        self.hasBipolarOrManiaRisk = hasBipolarOrManiaRisk
        self.hasSeizureDisorder = hasSeizureDisorder
        self.hasFallRisk = hasFallRisk
        self.hasUnstableCardiopulmonaryCondition = hasUnstableCardiopulmonaryCondition
        self.completedAt = completedAt
        self.updatedAt = updatedAt
    }
    
    // Computed properties for clinical logic
    var stopBangScore: Int {
        let answers: [Bool?] = [
            stopSnoring, stopTired, stopObservedApnea, stopHighBloodPressure,
            bangBMIOver35, bangAgeOver50, bangNeckOver40Cm, bangSexAssignedMale
        ]
        return answers.compactMap { $0 }.filter { $0 }.count
    }
    
    var isHighOSARisk: Bool {
        let score = stopBangScore
        if score >= 5 { return true }
        if score >= 3 {
            let isMale = bangSexAssignedMale == true
            let hasHighBMI = bangBMIOver35 == true
            let hasThickNeck = bangNeckOver40Cm == true
            if isMale || hasHighBMI || hasThickNeck {
                return true
            }
        }
        return false
    }
    
    var contraindicationsFlagged: Bool {
        return hasBipolarOrManiaRisk || hasSeizureDisorder || hasFallRisk || hasUnstableCardiopulmonaryCondition
    }
}

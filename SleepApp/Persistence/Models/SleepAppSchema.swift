import Foundation
import SwiftData

enum SleepAppSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            ClinicalProfile.self,
            DiaryEntry.self,
            CompressionPlan.self,
            WeeklyReview.self
        ]
    }
}

typealias CurrentSchema = SleepAppSchemaV1

enum AppSchemaMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SleepAppSchemaV1.self]
    }
    
    static var stages: [MigrationStage] {
        [] // No migrations yet
    }
}

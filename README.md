# SleepApp

A native, privacy-first iPhone application for Cognitive Behavioral Therapy for Insomnia (CBT-I).

## Project Goals
- Follows established CBT-I protocols (CSD math, accurate Titration rules)
- Operates almost entirely on-device, offline-first.
- Prioritizes privacy by keeping all personal sleep data on the user’s iPhone using SwiftData.
- Integrates with Apple Health (HealthKit) only after explicit user permission.
- Does not require user accounts or cloud storage.

## Architecture
- Native Swift / SwiftUI targeting iOS 17.0+.
- Thread-safe `@MainActor` UI and `VersionedSchema` design for SwiftData.
- Modular domain logic decoupled from UI and persistence.

## Development

Currently under development. Compile the core domain and persistence layers using:

```bash
swiftc -typecheck \
  SleepApp/Persistence/Models/SleepAppSchema.swift \
  SleepApp/Persistence/Models/ClinicalProfile.swift \
  SleepApp/Persistence/Models/DiaryEntry.swift \
  SleepApp/Persistence/Models/CompressionPlan.swift \
  SleepApp/Persistence/Models/WeeklyReview.swift \
  SleepApp/Domain/Diary/DiaryValidation.swift \
  SleepApp/Domain/Treatment/CBTIEngine.swift \
  SleepApp/Persistence/Repositories/StorageService.swift \
  SleepApp/Integrations/HealthKit/HealthKitManager.swift
```

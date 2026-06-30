# SleepApp

[日本語のREADMEはこちら](README.ja.md)

A native, privacy-first iOS application for Cognitive Behavioral Therapy for Insomnia (CBT-I).

SleepApp is designed to help users track their sleep patterns, build healthy sleep habits, and implement CBT-I conditioning (such as sleep restriction and stimulus control) completely offline and privately.

## Key Features

- **On-Device CBT-I Engine**: Automatically computes sleep metrics (like Sleep Efficiency) and recommends sleep window adjustments using validated titration rules.
- **Offline & Private**: Built entirely using SwiftData to keep all personal logs on your device. No user accounts, no cloud sync, and no third-party data tracking.
- **Apple Health (HealthKit) Integration**: Optionally reads sleep analysis from Apple Health to pre-fill sleep diary entries.
- **Sleep School**: Interactive educational lessons regarding sleep science, sleep conditioning, and sleep hygiene.
- **Weekly Review & Titration**: Periodically evaluates sleep logs and guides the user through modifying their sleep schedules.
- **Dual Localization**: Complete English and Japanese UI support.

---

## Tech Stack & Architecture

- **Platform**: iOS 17.0+ (SwiftUI, Swift 5.9+)
- **Storage**: SwiftData (`VersionedSchema` model migrations)
- **Project Structure**: Modern Swift architecture separating Core Domain Logic, SwiftUI Features, and Persistence Layers.
- **Project Configuration**: XcodeGen (`project.yml`) to generate `.xcodeproj` dynamically and prevent git conflicts on project configuration files.

---

## Getting Started

### Prerequisites
- macOS running Xcode 15.0 or later.
- **XcodeGen**: Used to generate the Xcode project files. If you don't have it, install it via Homebrew:
  ```bash
  brew install xcodegen
  ```

### Project Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/SleepApp.git
   cd SleepApp
   ```

2. Generate the Xcode project:
   ```bash
   xcodegen generate
   ```

3. Open the generated project file:
   ```bash
   open SleepApp.xcodeproj
   ```

4. Build and run on an iOS simulator or physical device!

---

## Code Signing & Development Team

The [project.yml](project.yml) configuration is designed to be team-agnostic by referencing an environment variable:

```yaml
DEVELOPMENT_TEAM: ${DEVELOPMENT_TEAM}
```

To configure code signing for your developer account:

- **Option A (Environment Variable)**: Export your Apple Developer Team ID before generating the project:
  ```bash
  export DEVELOPMENT_TEAM="YOUR_TEAM_ID"
  xcodegen generate
  ```
- **Option B (Xcode UI)**: Simply run `xcodegen generate` and select your personal development team under **Signing & Capabilities** in Xcode.

---

## License

This project is licensed under the [GNU GPLv3 License](LICENSE).

# Task: De-medicalize Sleep App to Mitigate Liability (Lawyer Perspective)

## Objective
The application is a sleep conditioning/coaching app using sleep restriction and stimulus control techniques (traditionally known in academic literature as CBT-I components). Since the developer is not a certified physician, the application must not represent or advertise itself as a medical "treatment" or "therapy" for clinical disorders (like chronic insomnia or clinical sleep apnea). 

We need to review and plan changes to the copy, localization, and code comments/terms to ensure the developer is protected from medical liability (practicing medicine/offering treatments without a license), while preserving the subtle academic and clinical credibility of the underlying techniques.

## Guidelines & Legal Strategy (The "Lawyer" Persona)
1. **Reframe Terminology**:
   - Replace "treatment", "therapy", "clinical", "prescribed", "clinical bounds" with non-medical terms like "conditioning", "coaching", "program", "protocol", "schedule", "routine", "personal parameters", or "educational self-assessment".
   - Instead of "CBT-I Therapy" or "CBT-I Treatment", refer to it as "sleep schedule conditioning based on behavioral science principles" or "evidence-based sleep coaching methods."
2. **Strengthen Safety & Informational Disclaimers**:
   - Implement a clear, explicit informational disclaimer during onboarding: "This application is for educational and informational purposes only. It is not, and is not intended to be, a substitute for professional medical advice, diagnosis, or treatment. Always consult a physician or qualified healthcare provider before starting any program that alters your sleep schedule."
   - The screening questionnaire must be explicitly framed as an "Educational Safety Screening" or "Self-Assessment Checklist" to filter out individuals who may need medical supervision, rather than a diagnostic tool.
3. **Keep Subtle Academic/Clinical References**:
   - Retain peer-reviewed academic literature citations (e.g., Borbély, Bootzin, Spielman, Espie, AASM Guidelines) in the lessons as footnoted references. This serves as a subtle indicator of clinical backing without claiming the app itself is a medical device.
4. **Localization Alignment**:
   - Align Japanese localization (`Localizable.xcstrings`) to avoid legal terms in Japan like "治療" (treatment/therapy) or "診断" (diagnosis). Use terms like "コンディショニング" (conditioning), "プログラム" (program), "睡眠改善手法" (sleep improvement methods), and "セルフチェック" (self-check).

## Target Files to Review & Modify
- `SleepApp/Features/Onboarding/ScreeningView.swift`
- `SleepApp/Features/Common/DesignSystem.swift`
- `SleepApp/Features/Settings/SettingsView.swift`
- `SleepApp/Domain/Treatment/CBTILesson.swift` (Rename domain folder/files if appropriate, or keep internal naming but change user-facing titles/paragraphs)
- `SleepApp/Domain/Treatment/AIPromptGenerator.swift`
- `SleepApp/Resources/Localizable.xcstrings`

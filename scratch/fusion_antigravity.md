# Antigravity Analysis & Implementation Plan: Liability Mitigation & De-Medicalization

## 1. Legal Rationale & Strategy (Lawyer Persona)
To shield the developer from potential medical malpractice and regulatory liability (e.g., FDA/PMDA Software as a Medical Device classifications or unlicensed medical practice):
- **General Wellness Exception**: We must pivot user-facing communications from a clinical, therapeutic framing ("therapy", "treatment", "CBT-I therapy") to a lifestyle/wellness conditioning framing ("sleep schedule program", "behavioral conditioning", "personal sleep parameters").
- **Informational Purpose Only**: Explicitly state that the app is an educational tool. The screening questionnaire is not a diagnostic tool, but an safety-exclusion checklist based on common safety thresholds.
- **Academic Credibility**: Retaining formal citations (academic papers, clinical practice guidelines) in the lesson references anchors the science-backed credibility of the program without marketing the software itself as a clinical treatment.

---

## 2. Specific Code Modifications

### Component A: Onboarding Screening & Warnings
We will rephrase all clinical and therapeutic terms in the onboarding wizard.

#### `SleepApp/Features/Onboarding/ScreeningView.swift`
- **Line 104**:
  - *Current*: `Text("Let's customize your therapy.")`
  - *Change*: `Text("Let's personalize your sleep schedule.")`
- **Line 107**:
  - *Current*: `Text("A few brief clinical questions help set safe, effective therapy parameters. Your answers are stored only on this device and stay completely private.")`
  - *Change*: `Text("A few brief self-assessment questions help set safe, personalized sleep parameters. Your answers are stored only on this device and stay completely private.")`
- **Line 187**:
  - *Current*: `Text("8 validated indicators for obstructive sleep apnea risk.")`
  - *Change*: `Text("8 validated indicators to ensure schedule adjustments are appropriate.")` (Avoid making the screening look like an active medical diagnosis for sleep apnea).
- **Line 272**:
  - *Current*: `Text("These conditions require medical supervision during sleep restriction.")`
  - *Change*: `Text("These conditions require medical advice before altering your sleep schedule.")`

#### `SleepApp/Features/Common/DesignSystem.swift`
- **Line 222** (Inside `PhysicianAlertCard`):
  - *Current*: `Text("Your screening identified a condition that may need medical supervision during sleep restriction therapy.")`
  - *Change*: `Text("Your responses suggest you should consult a doctor before adjusting your sleep schedule.")`
- **Line 219**:
  - *Current*: `Text("Physician Consultation Required")`
  - *Change*: `Text("Physician Advice Recommended")`

#### `SleepApp/Features/Settings/SettingsView.swift`
- **Line 43**:
  - *Current*: `Text("Retaking the screening will reset your sleep therapy parameters. Your sleep logs will be preserved. Continue?")`
  - *Change*: `Text("Retaking the screening will reset your personalized sleep parameters. Your sleep logs will be preserved. Continue?")`
- **Line 119**:
  - *Current*: `Text("Your screening data helps verify if CBT-I is safe for you and determines your therapy bounds.")`
  - *Change*: `Text("Your answers help verify if sleep schedule conditioning is safe for you and determine your schedule parameters.")`

---

### Component B: Educational Lessons (`CBTILesson.swift`)
Reframer curriculum paragraphs to substitute medical terminology while leaving the citations untouched.

#### `SleepApp/Domain/Treatment/CBTILesson.swift`
- **Lesson 1 Paragraph 2**:
  - *Current*: `"...CBT-I uses a consistent schedule and, when appropriate, a limited sleep window..."`
  - *Change*: `"...Behavioral sleep conditioning uses a consistent schedule and, when appropriate, a limited sleep window..."`
- **Lesson 1 Paragraph 3**:
  - *Current*: `"...Tiredness does not prove that treatment is working. Report severe sleepiness..."`
  - *Change*: `"...Tiredness does not prove that the routine is working. Report severe sleepiness..."`
- **Lesson 1 Tips**:
  - *Current*: `"Avoid naps unless your clinician recommends one for safety."`
  - *Change*: `"Avoid naps unless recommended for safety or by a healthcare professional."`
- **Lesson 2 Paragraph 1**:
  - *Current*: `"...Stimulus control is an evidence-based CBT-I technique that rebuilds the connection..."`
  - *Change*: `"...Stimulus control is an evidence-based conditioning technique that rebuilds the connection..."`
- **Lesson 2 Paragraph 3**:
  - *Current*: `"...discuss any difficulty with your clinician."`
  - *Change*: `"...discuss any difficulty with your doctor."`
- **Lesson 3 Paragraph 1**:
  - *Current*: `"Sleep restriction therapy is one component of CBT-I. It temporarily limits time..."`
  - *Change*: `"Sleep window compression is a behavioral conditioning technique. It temporarily limits time..."`
- **Lesson 3 Paragraph 3**:
  - *Current*: `"Treatment may need to be paused..."`
  - *Change*: `"The schedule adjustments may need to be paused..."`
- **Lesson 3 Tips**:
  - *Current*: `"Do not lengthen or shorten your sleep window on your own."`
  - *Change*: `"Follow the schedule adjustments gradually for best results."` (Soften "prescribed" and restrictive commands).
- **Lesson 4 Paragraph 1**:
  - *Current*: `"...stimulus control and sleep restriction therapy."`
  - *Change*: `"...stimulus control and sleep schedule conditioning."`
- **Lesson 4 Paragraph 3**:
  - *Current*: `"...unless your clinician changes it for safety..."`
  - *Change*: `"...unless advised by a doctor for safety..."`
- **Lesson 5 Paragraph 1**:
  - *Current*: `"...especially early in treatment... sleepiness does not prove that the treatment is succeeding."`
  - *Change*: `"...especially early in the program... sleepiness does not prove that the routine is succeeding."`
- **Lesson 5 Paragraph 2**:
  - *Current*: `"...contact your clinician so the plan can be adjusted."`
  - *Change*: `"...consult a doctor to ensure this program is appropriate for you."`

*Note: Citations referencing Edinger (2021), Kyle (2014), Bootzin (1972), VA/DoD guidelines are left fully intact.*

---

### Component C: AI Prompt Generation
Rephrase instructions to the external or internal AI to prevent it from adopting a medical/clinical persona in its explanations.

#### `SleepApp/Domain/Treatment/AIPromptGenerator.swift`
- **English Prompt**:
  - Change `"expert sleep coach and clinical AI trained in Cognitive Behavioral Therapy for Insomnia (CBT-I)"` to `"educational sleep coach trained in evidence-based sleep conditioning techniques."`
  - Change `"Therapy: CBT-I (Cognitive Behavioral Therapy for Insomnia..."` to `"Method: Sleep window compression and stimulus control based on behavioral sleep science..."`
  - Change `"- Potential Sleep Apnea (Breathing Issue) Risk: ..."` (Keep the description but remove "clinical parameters").
- **Japanese Prompt**:
  - Change `"あなたは不眠症の認知行動療法（CBT-I）を専門とする睡眠コーチであり、優秀なAIです。"` to `"あなたは睡眠記録の振り返りと行動習慣化をサポートする、優秀な睡眠コーチAIです。"`
  - Change `"治療法: CBT-I（不眠症に対する認知行動療法。..."` to `"手法: 睡眠記録に基づく就寝パターンの習慣化（行動科学的なアプローチ。..."`

---

### Component D: Localization Catalogs (`Localizable.xcstrings`)
Update the translations for updated keys to ensure that Japanese users are not exposed to medical/clinical words:
- "治療" (therapy/treatment) -> "睡眠コンディショニング" (sleep conditioning) or "プログラム" (program).
- "臨床的" (clinical) -> "セルフチェック" (self-check) or "事前確認" (pre-check).
- "治療パラメータ" -> "睡眠スケジュール設定".
- "CBT-I (認知行動療法)" -> "行動科学的アプローチ" or "睡眠の習慣化手法".

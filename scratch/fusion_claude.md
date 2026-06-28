# Claude Response: De-medicalize Sleep App — Liability Reduction

## Legal Strategy Summary

**Core principle:** Keep all clinical credibility via academic citations; strip medical framing only from user-visible copy. Internal Swift type names (`ClinicalProfile`, `CBTILesson`, `CBTIEngine`) stay unchanged — they are invisible to users and renaming them across `project.pbxproj` carries breakage risk with no legal benefit.

**Terminology map:**
| Remove | Replace with |
|--------|-------------|
| therapy / treatment | program / conditioning |
| clinical | evidence-based / safety |
| prescribed | scheduled |
| clinician | healthcare provider |
| my doctor | a healthcare provider |
| screening (for conditions) | self-assessment |
| 治療 / 療法 | プログラム / コンディショニング |
| 診断 | セルフチェック |
| 医師の許可 | 医療機関へのご相談 |

---

## 1. ScreeningView.swift

### 1a. Add onboarding legal disclaimer card (welcome step)

Insert **before** the `screeningPreviewRow` card in `welcomeStep`, after the headline/subtitle block (after line 111). This is the highest-priority change — it is the first text users see before any questions:

```swift
// Educational disclaimer — must appear before screening begins
VStack(alignment: .leading, spacing: 6) {
    Label("Informational Use Only", systemImage: "info.circle.fill")
        .font(.roundedLabel())
        .foregroundStyle(Color.brand)
    Text("This app is for educational and informational purposes only. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider before starting any program that alters your sleep schedule.")
        .font(.roundedCaption())
        .foregroundStyle(Color.onSurface.opacity(0.75))
}
.padding(14)
.background(Color.primaryContainer.opacity(0.5))
.clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
```

### 1b. String replacements in ScreeningView.swift

| Line | Current | Replace with |
|------|---------|-------------|
| 104 | `"Let's customize your therapy."` | `"Let's set up your program."` |
| 107–109 | `"A few brief clinical questions help set safe, effective therapy parameters. Your answers are stored only on this device and stay completely private."` | `"A few brief self-assessment questions help configure safe, effective program parameters. Your answers are stored only on this device and never shared."` |
| 121 | `"Continue to Screening"` (button) | `"Begin Self-Assessment"` |
| 117 | `"4 questions about conditions requiring supervision"` | `"4 questions about conditions where guidance is recommended"` |
| 273 | `"These conditions require medical supervision during sleep restriction."` | `"These conditions may require medical guidance before starting a sleep schedule program."` |
| 277 | clinicalNote: `"Sleep restriction can trigger manic episodes — physician supervision is required before starting."` | `"Sleep restriction can trigger manic episodes in some individuals. Medical guidance is strongly recommended before starting."` |
| 278 | clinicalNote: `"Sleep deprivation lowers seizure threshold — CBT-I must be medically supervised."` | `"Sleep deprivation can lower the seizure threshold. Please consult a healthcare provider before starting this program."` |
| 289 | `"Could not save your screening: \(message)"` | `"Could not save your self-assessment: \(message)"` |

### 1c. Navigation titles — no change needed

Step titles (`"About You"`, `"Breathing Risks"`, `"Health Warnings"`) are factual, non-clinical. They do not make medical claims.

---

## 2. DesignSystem.swift — PhysicianAlertCard (lines 219–224)

```swift
// Before
Text("Physician Consultation Required")
Text("Your screening identified a condition that may need medical supervision during sleep restriction therapy.")

// After
Text("Healthcare Provider Consultation Recommended")
Text("Your self-assessment identified a condition where medical guidance is recommended before starting a sleep schedule program.")
```

---

## 3. SettingsView.swift

| Location | Current | Replace with |
|----------|---------|-------------|
| Alert title (line 37) | `"Retake Health Screening"` | `"Retake Safety Self-Assessment"` |
| Alert message (lines 42–44) | `"Retaking the screening will reset your sleep therapy parameters. Your sleep logs will be preserved. Continue?"` | `"Retaking the self-assessment will reset your sleep schedule parameters. Your sleep logs will be preserved. Continue?"` |
| Section label (line 115) | `"Health Screening"` | `"Safety Self-Assessment"` |
| Description (line 119) | `"Your screening data helps verify if CBT-I is safe for you and determines your therapy bounds."` | `"Your self-assessment helps determine whether this program is appropriate for you and guides your personal schedule parameters."` |
| Button (line 127) | `"Retake Health Screening"` | `"Retake Safety Self-Assessment"` |
| Export description (lines 201–202) | `"Export your sleep logs as a CSV file to share with your physician or sleep specialist."` | `"Export your sleep logs as a CSV file to share with your healthcare provider or sleep specialist."` |

---

## 4. CBTILesson.swift

The academic citations in all `citation:` fields are **left unchanged** — they are the credibility layer the task requires to keep.

### lesson1 (lines 29–31 tips; line 26 para 3)

```swift
// Tips
"Stay out of bed until your scheduled bedtime."           // was: "prescribed"
"Avoid naps unless a healthcare provider recommends one for safety."   // was: "your clinician"
"If sleepiness affects daily activities, contact a healthcare provider."  // was: "Report sleepiness..."

// Paragraph 3
// was: "Tiredness does not prove that treatment is working."
"Tiredness does not prove that the program is working. Report severe sleepiness, and do not drive or perform hazardous tasks while drowsy."
```

### lesson2 (line 44–45 para 3)

```swift
// was: "...discuss any difficulty with your clinician."
"These instructions must be adapted if getting out of bed creates a fall risk or mobility problem. If you use PAP therapy for sleep apnea, continue using it whenever you sleep and discuss any difficulty with your healthcare provider."
```

### lesson3 (line 60 para 1; line 62 para 3; line 65 tip 1)

```swift
// Paragraph 1
// was: "Sleep restriction therapy is one component of CBT-I."
"Sleep restriction — a key component of behavioral sleep science — temporarily limits time in bed so that it more closely matches the amount of sleep recorded in your diary."

// Paragraph 3
// was: "Treatment may need to be paused or adapted..."
"The program may need to be paused or adapted for severe daytime sleepiness, bipolar disorder, uncontrolled seizures, fall risk, shift work, or unstable medical or mental health conditions."

// Tip 1
"Stick to your scheduled bedtime and wake time, even on weekends."   // was: "prescribed"
```

### lesson4 (line 78 para 1; line 80–81 para 3; line 85 tip 3)

```swift
// Paragraph 1
// was: "A consistent wake time is a standard part of stimulus control and sleep restriction therapy."
"A consistent wake time is a foundational element of behavioral sleep science, including stimulus control and sleep restriction methods."

// Paragraph 3
// was: "Keep the prescribed wake time unless your clinician changes it..."
"Keep the scheduled wake time unless a healthcare provider changes it for safety, shift work, illness, or another medical reason."

// Tip 3
// was: "Ask your clinician before changing the schedule after a difficult night."
"Consult a healthcare provider before changing the schedule after a difficult night."
```

### lesson5 (line 96 para 1; lines 97–98 para 2; line 103 tip 3)

```swift
// Paragraph 1
// was: "...especially early in treatment."
"Sleep restriction and stimulus control can cause a temporary increase in daytime sleepiness, especially early in the program."

// Paragraph 2
// was: "...contact your clinician so the plan can be adjusted."
"If sleepiness becomes severe or interferes with safe daily activities, use the app's safety check and contact a healthcare provider so the schedule can be adjusted."

// Tip 3
// was: "Contact your clinician if sleepiness is severe or keeps getting worse."
"Contact a healthcare provider if sleepiness is severe or keeps getting worse."
```

---

## 5. AIPromptGenerator.swift

### English prompt (generateEnglishPrompt)

```swift
// Line 18 — system role
// was: "You are an expert sleep coach and clinical AI trained in Cognitive Behavioral Therapy for Insomnia (CBT-I).\n"
"You are an expert behavioral sleep coach familiar with evidence-based sleep conditioning methods, including the principles of Cognitive Behavioral Therapy for Insomnia (CBT-I).\n"

// Line 23 — profile label
// was: "- Therapy: CBT-I (Cognitive Behavioral Therapy for Insomnia - aligning time in bed with actual sleep to build sleep drive)\n"
"- Program: Behavioral sleep conditioning based on CBT-I science (aligning time in bed with actual sleep to build sleep pressure)\n"

// Line 109 — analysis question 3
// was: "...should I discuss adjusting my sleep opportunity window...with my doctor at my next review?\n"
"3. Based on these trends, is there a case for adjusting my sleep opportunity window (expanding, compressing, or holding steady)?\n"
```

### Japanese prompt (generateJapanesePrompt)

```swift
// Line 117 — system role
// was: "あなたは不眠症の認知行動療法（CBT-I）を専門とする睡眠コーチであり、優秀なAIです。\n"
"あなたは行動科学に基づく睡眠コンディショニングに精通したスリープコーチです。CBT-I（不眠症に対する認知行動療法）の原則を含む、科学的根拠のある手法を深く理解しています。\n"

// Line 121 — profile label
// was: "- 治療法: CBT-I（不眠症に対する認知行動療法。ベッドに入っている時間を実際の睡眠時間に近づけることで、睡眠の効率を高めます）\n"
"- プログラム: 行動科学に基づく睡眠コンディショニング（CBT-Iの科学的知見をベースに、就床時間を実際の睡眠時間に近づけることで眠りの質を高めます）\n"

// Lines 207–208 — analysis question 3
// was: "3. 次回の見直しに向けて...医師に相談すべき方向性について分かりやすく教えてください。\n"
"3. これらの傾向をもとに、睡眠可能時間の延長・短縮・現状維持について、どのような方向性が考えられますか？\n"
```

---

## 6. Localizable.xcstrings — Japanese values to update

Update only the `value` field in the `ja` locale. English keys are lookup keys and must not be changed.

| English key | Current JA value | Updated JA value |
|-------------|-----------------|-----------------|
| `"Let's customize your therapy."` | `"あなたに合った治療を設定しましょう。"` | `"あなたに合ったプログラムを設定しましょう。"` |
| `"A few brief clinical questions help set safe, effective therapy parameters. Your answers are stored only on this device and stay completely private."` | `"安全で効果的な治療内容を設定するために、いくつかの簡単な質問にお答えください。回答はこのデバイス内にのみ保存され、外部には共有されません。"` | `"安全で効果的なプログラムを設定するために、いくつかの自己チェックの質問にお答えください。回答はこのデバイス内にのみ保存され、外部には共有されません。"` |
| `"Let's make sure CBT-I is right for you."` | `"CBT-I（認知行動療法）がご自身に合っているか確認しましょう。"` | `"この睡眠コンディショニングプログラムがご自身に適しているか確認しましょう。"` |
| `"A tighter window can temporarily increase sleepiness. Treatment may need to be paused or adapted for severe daytime sleepiness..."` | `"...治療の中断や調整が必要です。"` | `"...プログラムの一時停止や調整が必要です。"` |
| `"A consistent wake time is a standard part of stimulus control and sleep restriction therapy. Getting up at the planned time every day reduces day-to-day changes in your sleep schedule."` | `"一定の起床時刻は、刺激制御法と睡眠制限療法の標準的な取り組みです。毎日決めた時刻に起きることで、日による睡眠スケジュールのずれを減らします。"` | `"一定の起床時刻は、行動科学に基づく睡眠コンディショニングの重要な要素です。毎日決めた時刻に起きることで、日による睡眠スケジュールのずれを減らします。"` |
| `"After a poor night, sleeping late may make the next bedtime harder. Keep the prescribed wake time unless your clinician changes it..."` | `"眠れなかった翌朝に遅くまで寝ると、次の夜に眠りにくくなることがあります。安全、交代制勤務、病気などの理由で医療者が変更しない限り、決められた起床時刻を守ってください。"` | `"眠れなかった翌朝に遅くまで寝ると、次の夜に眠りにくくなることがあります。安全、交代制勤務、病気などの理由で医療機関から変更を勧められない限り、決めた起床時刻を守りましょう。"` |
| `"Sleep restriction and stimulus control can cause a temporary increase in daytime sleepiness, especially early in treatment."` | `"睡眠制限療法と刺激制御法では、特に治療初期に日中の眠気が一時的に強まることがあります。"` | `"睡眠制限と刺激制御では、特にプログラム開始初期に日中の眠気が一時的に強まることがあります。"` |
| `"Consistency is what unlocks the treatment's full benefit."` | `"継続的に守ることで、治療の効果が最大化されます。"` | `"継続的に取り組むことで、プログラムの効果が最大化されます。"` |
| `"One or more contraindications flagged. CBT-I sleep restriction requires physician clearance before starting."` | `"禁忌事項に該当しました。CBT-Iの睡眠制限を開始する前に、医師の許可を得る必要があります。"` | `"注意事項に該当しました。睡眠スケジュールプログラムを開始する前に、医療機関にご相談されることをお勧めします。"` |
| `"Based on your answers, please discuss CBT-I sleep restriction with your physician before proceeding. You may continue, but do so with caution."` | `"回答内容に基づき、先に進む前にCBT-Iの睡眠制限について医師にご相談ください。そのまま続けることも可能ですが、十分にご注意ください。"` | `"回答内容に基づき、先に進む前に医療機関にご相談されることをお勧めします。そのまま続けることも可能ですが、十分にご注意ください。"` |
| `"Sleep deprivation lowers seizure threshold — CBT-I must be medically supervised."` | `"睡眠不足はけいれん発作の閾値を下げるため、CBT-Iは医師の指導のもとで行う必要があります。"` | `"睡眠不足はけいれん発作のリスクを高める可能性があります。このプログラムを開始する前に医療機関へのご相談をお勧めします。"` |
| `"Managing early-treatment sleepiness safely and effectively."` | `"治療初期の眠気を安全かつ効果的に管理する。"` | `"プログラム開始初期の眠気を安全かつ効果的に管理する。"` |
| `"Managing early-treatment sleepiness without compromising safety."` | `"安全を優先しながら、治療初期の眠気に対処する。"` | `"安全を優先しながら、プログラム開始初期の眠気に対処する。"` |

### New JA strings to add (currently English-only)

These keys exist in English but lack JA translations. Add them:

| English key | JA value to add |
|-------------|----------------|
| `"Retaking the screening will reset your sleep therapy parameters. Your sleep logs will be preserved. Continue?"` | `"自己チェックをやり直すと、睡眠スケジュールのパラメータがリセットされます。睡眠記録は保持されます。続けますか？"` |
| `"Physician Consultation Required"` | `"医療機関へのご相談をお勧めします"` |
| `"Your screening identified a condition that may need medical supervision during sleep restriction therapy."` | `"自己チェックの結果、睡眠スケジュールプログラムを開始する前に医療機関へのご相談をお勧めする状態が確認されました。"` |

### New keys to add (new disclaimer strings from step 1a)

```json
"Informational Use Only" : {
  "localizations" : {
    "ja" : {
      "stringUnit" : {
        "state" : "translated",
        "value" : "ご利用にあたって"
      }
    }
  }
},
"This app is for educational and informational purposes only. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare provider before starting any program that alters your sleep schedule." : {
  "localizations" : {
    "ja" : {
      "stringUnit" : {
        "state" : "translated",
        "value" : "このアプリは教育・情報提供を目的としたものであり、医療上のアドバイス、診断、または治療の代替となるものではありません。睡眠スケジュールを変更するプログラムを開始する前に、必ず医療機関にご相談ください。"
      }
    }
  }
}
```

---

## 7. Internal naming — no rename recommended

**Keep all internal Swift names as-is:**

- `ClinicalProfile`, `CBTIEngine`, `CBTILesson`, `CompressionPlan` — never surfaced in UI text
- `cbti_completed_lesson_ids` (UserDefaults key) — internal storage
- Domain folder `SleepApp/Domain/Treatment/` — development artifact

Renaming internal type names and the domain folder requires coordinated updates to `project.pbxproj` plus every import site. Legal exposure is exclusively in user-visible strings; internal identifiers carry zero regulatory risk.

---

## 8. Strings to keep unchanged (credibility anchors)

These should **not** be changed — they are the academic citation layer that provides implicit clinical credibility without making medical claims:

- All `citation:` field content in `CBTILesson.swift` (Borbély, Bootzin, Spielman, Espie, AASM, VA/DoD)
- `"CBT-I Core Curriculum"` — referring to the academic curriculum by name is legitimate
- `"Clinical References"` section label in lesson detail — cites peer-reviewed papers, not clinical practice
- `"Sleep Apnea Risk — STOP-BANG"` — citing a published validated tool by name is safer than paraphrasing
- `"8 validated indicators for obstructive sleep apnea risk."` — accurately describes the published tool
- OSA-risk 6-hour floor logic in `saveAndComplete()` — a safety feature, not a medical claim

---

## 9. Implementation order

1. **DesignSystem.swift** — two-line PhysicianAlertCard rename (fastest, isolated)
2. **ScreeningView.swift** — disclaimer card insertion + string swaps (highest liability surface)
3. **SettingsView.swift** — five string swaps
4. **CBTILesson.swift** — tips/paragraphs (citations untouched)
5. **AIPromptGenerator.swift** — system role + profile label, both locales
6. **Localizable.xcstrings** — JA values per table above, plus two new disclaimer keys

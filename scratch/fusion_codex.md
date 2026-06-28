# De-medicalization design and implementation response

## Recommendation

Treat this as a product-behavior change, not a terminology cleanup. The current app makes individualized safety judgments, displays a live apnea-risk score, calls its schedule a therapy, and creates an active sleep-window plan even when the user reports a condition that the UI says requires medical supervision. A disclaimer cannot cure that contradiction.

The safest product position is an educational sleep-schedule conditioning app with two modes:

1. **Sleep diary and education:** available to everyone.
2. **Schedule conditioning:** available only when the educational safety self-check does not route the user to professional review.

If any breathing-risk rule or additional safety flag fires, complete onboarding in diary-only mode and do not create, activate, or adjust a sleep-window plan. The app should tell the user to discuss sleep-schedule changes with a qualified healthcare professional. It should not say that it detected, diagnosed, cleared, or treated a condition.

This reduces risk; it does not guarantee that the app falls outside medical-device, consumer-protection, or professional-practice rules. The final product, App Store copy, privacy disclosures, and website should receive review from counsel familiar with the launch jurisdictions, especially the United States and Japan. A licensed sleep professional should separately review the safety rules. Marketing and behavior matter more than internal class names.

## Priority 0: correct the onboarding behavior

### Add informed-purpose acknowledgment

Make the first onboarding screen **Educational Safety Check** and show this text before any questions:

> This application is for educational and informational purposes only. It is not, and is not intended to be, a substitute for professional medical advice, diagnosis, or treatment. Always consult a physician or qualified healthcare provider before starting any program that alters your sleep schedule.

Require an unchecked acknowledgment:

> I understand that this app provides education and self-tracking, not medical care.

The Continue button should remain disabled until the user checks it. Store a local `disclaimerVersion` and `disclaimerAcceptedAt` so a materially revised notice can be shown again. Do not describe this as consent to treatment.

The Japanese text should convey the same limit without presenting the app as providing `診断` or `治療`:

> このアプリは、教育および情報提供のみを目的としています。医師などの資格を有する医療専門職による助言・判断・医療行為の代わりとなるものではありません。睡眠スケジュールを変更するプログラムを始める前に、医師または資格を有する医療専門職に相談してください。

Acknowledgment:

> このアプリは医療行為ではなく、学習と自己記録のためのものであることを理解しました。

Avoid the current promise that answers “stay completely private.” The app supports export and generates content for external AI services. Use a narrower factual statement:

> Your answers are stored on this device and used to apply the app's safety limits. They leave the app only when you choose to export or share them.

Japanese:

> 回答はこのデバイスに保存され、アプリの安全設定に使用されます。エクスポートまたは共有を選んだ場合を除き、アプリの外部には送信されません。

### Replace the medical-screening presentation

In `ScreeningView.swift`:

- `About You` becomes `Educational Safety Check` (`安全のためのセルフチェック`).
- `Breathing Risks` becomes `Breathing During Sleep` (`睡眠中の呼吸について`).
- `Health Warnings` becomes `Additional Safety Check` (`追加の安全チェック`).
- `DiagnosticCard` becomes `SafetyQuestionCard`.
- `clinicalNote` becomes `contextNote`.
- `contraindicationsCard` and `hasContraindication` become `additionalSafetyCard` and `requiresProfessionalReview`.
- “Let's customize your therapy” becomes “Let's set up your sleep routine” (`睡眠習慣の設定を始めましょう`).
- “A few brief clinical questions…” becomes “These questions help the app decide whether schedule conditioning is appropriate without professional guidance. This self-check does not diagnose any condition.”
- “Continue to Screening” becomes “Start Self-Check” (`セルフチェックを始める`).

Do not show `stopBangScore`, Low/Intermediate/High labels, a risk meter, “High apnea risk detected,” or a claim that six hours is a safe floor. Keep the questionnaire and scoring rule internal as a conservative routing mechanism. A user-facing score looks like an individualized diagnostic result and invites the user to rely on it.

The breathing card can say:

> These questions are adapted from a published breathing-risk checklist. They are used only to decide whether you should talk with a healthcare professional before changing your sleep schedule. They do not diagnose sleep apnea.

Japanese:

> 公開されている呼吸リスクのチェック項目を参考にしています。睡眠スケジュールを変更する前に医療専門職へ相談したほうがよいかを確認するためのもので、病気の有無を判断するものではありません。

The additional-safety introduction should read:

> Changing time in bed can increase sleepiness. If any item applies to you, use the diary and educational features only and talk with a qualified healthcare professional before starting schedule conditioning.

It is appropriate to name bipolar disorder, seizures, fall risk, heart or lung conditions, PAP use, and dangerous drowsiness. Those factual safety warnings should remain. Remove language such as “CBT-I must be medically supervised,” “therapy is working,” and “physician clearance required.”

### Route flagged users to tracking-only mode

`saveAndComplete()` currently always constructs an active `CompressionPlan`. Change the storage API to accept an optional initial plan and persist an explicit program mode:

```swift
enum ProgramMode: String, Codable {
    case scheduleConditioning
    case trackingOnly
}

let requiresReview = profile.isHighOSARisk || profile.additionalSafetyFlagsPresent
let mode: ProgramMode = requiresReview ? .trackingOnly : .scheduleConditioning
let initialPlan = requiresReview ? nil : SleepWindowPlan.initial

try storage.completeOnboarding(
    profile: profile,
    programMode: mode,
    initialPlan: initialPlan
)
```

The same rule must guard the dashboard, weekly review engine, notifications, deep links, and any code path that creates or reactivates a plan. UI-only disabling is insufficient.

For a flagged result, replace `PhysicianAlertCard` with `ProfessionalReviewCard`:

**Title:** Talk with a healthcare professional before changing your schedule

**Body:** Your answers indicate that changing your time in bed may require individual guidance. You can still use the sleep diary and educational lessons. This self-check does not diagnose a condition.

**Primary action:** Continue with Sleep Diary Only

Japanese:

**Title:** 睡眠スケジュールを変える前に医療専門職へ相談してください

**Body:** 回答内容から、ベッドで過ごす時間の変更には個別の助言が必要な可能性があります。睡眠日誌と学習コンテンツは引き続き利用できます。このセルフチェックは病気の有無を判断するものではありません。

**Action:** 睡眠日誌のみ利用する

Do not offer a “continue anyway” path into automated schedule conditioning. If the product later supports professional activation, design and review that workflow separately rather than relying on a self-attestation checkbox.

## File-by-file changes

### `SleepApp/Features/Onboarding/ScreeningView.swift`

Implement the acknowledgment and tracking-only routing above. Remove the visible STOP-BANG score and result category. Rename medical UI types and variables. Keep the factual safety questions, but rewrite explanatory notes as cautious context rather than causal or diagnostic claims. For example:

- “Witnessed apneas are the most specific clinical predictor of OSA” becomes “Someone noticing pauses in breathing is a reason to discuss your sleep with a healthcare professional.”
- “Testosterone promotes…” becomes “This item is part of the published checklist used for the app's safety routing.” Avoid a simplified causal explanation that the app does not need.
- “Sleep deprivation lowers seizure threshold — CBT-I must be medically supervised” becomes “Reducing time in bed may be unsafe for people with seizures. Talk with a qualified healthcare professional before changing your schedule.”

Do not label the self-check “validated” unless the app reproduces the instrument, scoring, population, and interpretation exactly and counsel has approved the claim. “Adapted from” is the more accurate position for this interface.

### `SleepApp/Features/Common/DesignSystem.swift`

Rename `PhysicianAlertCard` to `ProfessionalReviewCard` and use the copy above. `SafetyBannerView` can remain, but “Your sleep time will not be reduced at your next review” should be framed as an app action: “The app will keep your current sleep window at the next check-in.” This avoids implying a clinical review.

The typography helper names `serifTitle` and similar comments have no medical significance and do not need changing.

### `SleepApp/Features/Settings/SettingsView.swift`

Use **Educational Safety Check** instead of **Health Screening**.

Replace:

> Your screening data helps verify if CBT-I is safe for you and determines your therapy bounds.

with:

> Your answers help the app apply conservative limits and decide whether schedule conditioning should be available. This self-check does not provide medical clearance.

Replace “Retake Health Screening” with “Retake Safety Self-Check.” Replace the alert body with:

> Retaking the self-check will reset your schedule-conditioning settings. Your sleep logs will be preserved. Continue?

When the user retakes it, deactivate any active plan before returning to onboarding. The current `clearClinicalProfile()` leaves plans behind, which could let a schedule remain active without a current safety profile.

“Share with your physician or sleep specialist” is acceptable because it describes an optional recipient, not an app service. A more neutral version is “share with a healthcare professional of your choice.”

### `SleepApp/Domain/Treatment/CBTILesson.swift`

Keep the research citations and preserve publication titles verbatim, including words such as “treatment,” “clinical,” and “insomnia.” Bibliographic titles are an allowlisted exception, not product claims. Present them under **Research References** (`参考文献`), not **Clinical References** (`臨床的根拠`). Do not imply that citation of a guideline means the app itself is endorsed, certified, or equivalent to the intervention studied.

Rewrite lesson prose and tips:

- `CBT-I uses…` becomes `Behavioral sleep research describes…` or `This program uses…`.
- `sleep restriction therapy` becomes `sleep-window conditioning`.
- `treatment` becomes `program`.
- `prescribed bedtime` becomes `planned bedtime`.
- `clinician` becomes `qualified healthcare professional` when professional input is genuinely needed.
- `Managing early-treatment sleepiness` becomes `Managing early-program sleepiness`.
- `Sleepiness does not prove that treatment is working` becomes `Sleepiness is a safety signal, not a measure of progress`.

Use this wording for the central lesson:

> Sleep-window conditioning temporarily limits time in bed so that it more closely reflects the sleep recorded in your diary. Behavioral sleep research has studied similar methods as part of CBT-I. This app provides an educational, self-guided adaptation and does not provide CBT-I therapy.

That sentence preserves academic context while drawing a clean boundary around the product.

Rename the nonpersistent type `CBTILesson` to `SleepEducationLesson` and the folder `Domain/Treatment` to `Domain/Conditioning` when convenient. Keep the existing UserDefaults key `cbti_completed_lesson_ids` or migrate it so users do not lose progress.

Do not casually rename SwiftData types such as `ClinicalProfile` or `CompressionPlan`; model-type renames can require a schema migration. User-facing changes are urgent. Persistent-type cleanup belongs in a versioned migration, with `SafetyProfile` and `SleepWindowPlan` as the eventual names.

### `SleepApp/Domain/Treatment/AIPromptGenerator.swift`

The current opening, “expert sleep coach and clinical AI trained in CBT-I,” is a direct medical-role claim. Replace it with:

```text
Help me summarize my personal sleep diary for educational purposes. Do not diagnose a condition, provide medical advice, or recommend changes to medication, breathing devices, or my sleep schedule. Describe patterns in plain language, state uncertainty, and suggest questions I may want to discuss with a qualified healthcare professional.
```

Remove `Therapy: CBT-I`, “Potential Sleep Apnea Risk: High/Low,” the four disorder flags, “target is 90% or higher,” and requests to decide whether the window should expand or compress. By default, the prompt should contain diary observations and the user's current planned schedule only. Health answers should not be copied into an external-AI prompt unless the user separately chooses each category after seeing a preview.

Safer analysis questions are:

1. What patterns appear in my sleep timing, time awake in bed, and daytime sleepiness?
2. Which observations are consistent, and which may reflect too little data?
3. What questions could I bring to a qualified healthcare professional?
4. What low-risk routine ideas could I consider that do not change my sleep window, medication, or medical devices?

Apply the same framing in Japanese. Start with:

```text
個人の睡眠日誌を、学習目的で整理してください。病気の有無を判断したり、医学的な助言をしたり、薬・呼吸機器・睡眠スケジュールの変更を勧めたりしないでください。データから読み取れる傾向と不確かな点を分け、医療専門職に相談するときの質問案を示してください。
```

The dashboard currently calls the generated prompt “privacy-safe.” Remove that guarantee. Use:

> Create a structured summary from selected sleep-log fields. Review and remove anything you do not want to share before pasting it into an external AI service. That service's privacy terms will apply.

Prompt instructions reduce risk but cannot force a third-party model to comply. The preview, field selection, and external-service warning are the real user controls.

### `SleepApp/Resources/Localizable.xcstrings`

Move the revised UI to stable semantic keys instead of using full English sentences as keys. Examples:

```text
onboarding.disclaimer.title
onboarding.disclaimer.body
onboarding.disclaimer.acknowledgment
onboarding.safety_check.title
onboarding.professional_review.title
onboarding.professional_review.body
settings.safety_check.description
ai_prompt.external_service_warning
education.research_references
```

Add complete English and Japanese values in the same change. Changing a Swift source sentence without replacing or migrating its source-text key will leave stale catalog entries and can silently fall back to English.

Audit all active noncitation strings for `therapy`, `treatment`, `clinical`, `prescribed`, `diagnosis`, `CBT-I`, `治療`, `診断`, `臨床`, `処方`, `療法`, and `セラピー`. The current catalog contains older high-risk copy that is no longer present in the listed Swift files, including cure/remission percentages, “the therapy working,” “most clinically effective treatment,” and “therapeutic” schedule claims. Delete obsolete entries after confirming they have no callers. Do not alter those words when they occur inside an exact publication title.

## Naming policy

Use these terms consistently in UI, accessibility labels, notifications, exported headings, AI prompts, screenshots, App Store metadata, and support pages:

| Avoid as an app claim | Preferred product term |
|---|---|
| CBT-I therapy or treatment | sleep-schedule conditioning based on behavioral sleep research |
| sleep restriction therapy | sleep-window conditioning |
| prescription or prescribed time | plan, planned time, or schedule |
| patient | user or person |
| clinical screening | educational safety self-check |
| diagnosis or detected condition | answer that suggests professional review |
| clearance or safe for you | schedule conditioning is available under the app's conservative rules |
| clinical parameters or bounds | app settings, personal schedule, or safety limits |
| clinician, when no care relationship exists | qualified healthcare professional |

`CBT-I`, `treatment`, and `clinical` may remain inside exact citations and in a restrained educational sentence explaining the research lineage. They should not appear in feature names, calls to action, efficacy claims, AI roles, or personalized results.

## Verification and release gate

Add tests before shipping:

- Every safety flag and every high breathing-risk route produces `trackingOnly` and no active plan.
- Retaking the self-check deactivates existing plans before deleting the prior answers.
- Weekly review and deep links cannot create or modify a plan in tracking-only mode.
- The disclaimer checkbox starts unchecked, blocks continuation, and records its version and timestamp.
- English and Japanese UI tests cover the disclaimer, self-check, professional-review result, Settings text, lessons, and external-AI warning.
- A source and string-catalog scan rejects restricted product terms outside an allowlist containing the disclaimer and exact citations.
- Existing users with a safety flag are migrated to tracking-only mode on upgrade; do not grandfather an active schedule merely because it already exists.
- Build and run localization validation after deleting stale catalog entries.

Release only after code, localization, App Store metadata, screenshots, privacy disclosures, export copy, and support content tell the same story. The strongest liability mitigation is consistent behavior: the app educates, records, applies conservative limits, and steps aside when individualized professional judgment may be needed.

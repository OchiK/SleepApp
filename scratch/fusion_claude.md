# Claude: Sleep App UI/UX Audit — Zero Friction & Sustainable Engagement

## Executive Summary

After reading all nine core files, I found the design system and engineering are solid. The palette is coherent, the CBTI engine is clinically correct, and the component library is consistent. The friction and anxiety risks are concentrated in three specific areas: (1) the flat-form onboarding that front-loads clinical terminology, (2) two color choices in DiaryEntryView that inadvertently signal distress during normal logging, and (3) the absence of emotionally-framed copy between CBTIEngine's machine-readable reason codes and whatever WeeklyReviewView will display. Below is the full audit, ordered by impact.

---

## 1. Onboarding & Screening (`ScreeningView.swift`)

### What's Working
The `DiagnosticCard` component is well-designed. Icon + question + clinical note + toggle is a clean, accessible layout. The live risk gauge animating on scroll is satisfying. `PhysicianAlertCard` and `SafetyBannerView` are visually correct.

### Problems Found

**P0 — Cognitive wall**: All 12 questions appear simultaneously on a single scrollable screen. A user encounters this at first launch, often already sleep-deprived and anxious about a new health intervention. The section label "STOP-BANG" and clinical notes referencing "pharyngeal soft tissue" and "OSA" are visible immediately, creating clinical distance before trust is established.

**P1 — Live risk score anchors responses**: `riskScoreCard` renders while the user is still answering STOP-BANG questions. A user who scores 2/8 while filling in the form may see their gauge shift to "Intermediate" mid-entry, creating health anxiety and potentially biasing remaining answers.

**P1 — Physician alert is a blocking system modal**: When `isHighOSARisk || hasContraindication`, pressing "Complete Screening" fires `.alert("Physician Consultation Recommended")` with a jarring "I understand — continue" button label. This is the worst moment to use a system alert — it feels like a legal disclaimer, not clinical guidance.

**P2 — Navigation title**: "Initial Health Check" is clinical and formal. It sets an anxious, administrative tone before a single question is answered.

### Recommendations

**Convert to a 3-step wizard** (no new dependencies — just `@State private var step = 0` + `TabView` in non-swipeable mode or a manual step driver):

```
Step 1: Welcome
        "A few quick questions"
        moon.stars icon, 2-sentence warm framing, "Let's get started →"

Step 2: Sleep Apnea Risk (8 STOP-BANG toggles)
        No live risk gauge visible. Save riskScoreCard for Step 3.

Step 3: Health Safety (4 contraindication toggles)
        If any flag → skip system alert entirely. Show a dedicated
        "Before you start" results screen (not a modal) with:
        - "We noticed you flagged [X]. Many people with [X] complete
           CBT-I successfully with their doctor's support."
        - Soft CTA: "I'll mention this to my doctor" (saves profile, proceeds)
        - Not a blocking wall — empathy first, safety second
```

**Progressive disclosure of clinical notes**: Collapse `clinicalNote` by default. Render a small `(i)` chip that expands inline on tap. This alone eliminates ~60% of the text density on the STOP-BANG card.

```swift
// DiagnosticCard — add collapsed state
@State private var isExpanded = false

// Replace fixed clinicalNote display with:
if isExpanded {
    Text(clinicalNote)
        .font(.roundedCaption())
        .foregroundStyle(Color.seNeutral)
        .transition(.opacity.combined(with: .move(edge: .top)))
}
Button {
    withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
} label: {
    Label(isExpanded ? "Less" : "Why does this matter?", systemImage: "info.circle")
        .font(.roundedCaption().weight(.medium))
        .foregroundStyle(Color.brand)
}
```

**Rename title**: `"Initial Health Check"` → `"About You"`.

---

## 2. Daily Logging (`DiaryEntryView.swift` + `SleepDialView.swift`)

### What's Working
The circular dial is the strongest UX element in the app. 24h with midnight at top, moon/sun handles, arc-gap visualization of SOL/WASO — this is genuinely distinctive design that rewards the user's effort with a beautiful visual summary of their night. The `JournalDatePicker` sheet pattern is clean.

### Problems Found

**P0 — MinuteSlider uses warning amber as default tint**

```swift
// DiaryEntryView.swift line 479
.tint(Color.seWarning)   // amber on every slider, always
```

The SOL and WASO sliders are permanently amber. Every interaction signals "warning" even when the values are clinically normal (SOL ≤30 min, WASO ≤30 min are unremarkable). This is the single highest-impact change in the codebase — amber should only activate above clinical thresholds.

Fix in `MinuteSlider`:
```swift
struct MinuteSlider: View {
    let label: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    var warningThreshold: Int = Int.max   // callers set threshold

    private var sliderTint: Color {
        value > warningThreshold ? Color.seWarning : Color.brand
    }

    var body: some View {
        // ...existing body...
        Slider(...)
            .tint(sliderTint)
    }
}
```

In `DiaryEntryView`, call with thresholds:
```swift
MinuteSlider(label: "Time to fall asleep",
             value: $viewModel.sleepOnsetLatencyMinutes,
             range: 0...180,
             warningThreshold: 30)

MinuteSlider(label: "Awake during the night",
             value: $viewModel.wakeAfterSleepOnsetMinutes,
             range: 0...300,
             warningThreshold: 45)
```

**P1 — Save confirmation is a modal requiring a tap**: `alert("Entry Saved")` + "OK" dismissal is friction at the exact moment the user wants to close the app and go back to sleep. Replace with a transient overlay:

```swift
// Replace showSavedAlert alert with a ZStack overlay in formContent:
if showSavedAlert {
    VStack(spacing: 8) {
        Image(systemName: "checkmark.circle.fill")
            .foregroundStyle(Color.brandAction)
            .font(.system(size: 52))
        Text("Logged")
            .font(.serifTitle2())
            .foregroundStyle(Color.onSurface)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.appBackground.opacity(0.92))
    .transition(.opacity)
    .onAppear {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { showSavedAlert = false }
            resetForm()
        }
    }
}
```

**P1 — Safety card creates daily deficit signaling**: The toggle "I felt unsafe due to sleepiness today" is the right data to collect, but seeing it every single day normalizes the question as something to be worried about. The common case (no safety concern) forces the user to consciously register and dismiss a risk question on every log.

Recommendation: Move the safety toggle to an expandable "Anything else?" disclosure section at the bottom, collapsed by default. The rare case that needs it is still accessible; the common case doesn't encounter it.

```swift
// Replace safetyCard and notesCard with:
@State private var showExtras = false

// In formContent VStack, after ratingsCard:
notesCard
Button {
    withAnimation(.spring(response: 0.3)) { showExtras.toggle() }
} label: {
    Label(showExtras ? "Less" : "Anything else to note?",
          systemImage: showExtras ? "chevron.up" : "chevron.down")
        .font(.roundedCaption().weight(.medium))
        .foregroundStyle(Color.seNeutral)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
}
if showExtras {
    safetyCard
        .transition(.opacity.combined(with: .move(edge: .top)))
}
```

**P2 — HealthKit auto-fill is a manual button**: Currently `healthKitButton` requires a tap to populate the form. If HealthKit permission is already granted, auto-fill should trigger on view appear with a brief shimmer state. The button becomes a "Refresh from Health" option shown after initial auto-fill runs.

**P2 — WASO gap is always centered**: In `DialCanvas`, WASO is placed at the midpoint of the sleep window (`mid = (asleepStart + endDeg) / 2`). Real wake episodes typically occur in the latter third of sleep (REM-heavy, cortisol rise). A centered gap may feel inaccurate to users with early-morning awakening, which is the most common insomnia presentation. Consider placing the gap at 65–70% of the window instead of 50%.

**P3 — Haptic feedback on dial snap**: Add `UIImpactFeedbackGenerator(style: .light).impactOccurred()` inside `snap(binding:to:diameter:)` when `totalMinutes` changes. Zero visual cost, high tactile satisfaction that confirms accuracy.

---

## 3. Weekly Review & Titration (`CBTIEngine.swift` + WeeklyReviewView)

### What's Working
The engine logic is clinically correct. Tiered SE thresholds (≥90% expand, 85–89% hold, <85% compress), minimum floor enforcement, and the safety hold hierarchy are all standard CBT-I protocol. The `TitrationResult` struct is clean and expressive.

### Problems Found

**P0 — Reason codes are machine strings exposed to UX**: `reasonCode` values are `"se_lt_85"`, `"se_ge_90"`, `"safety_contraindication_or_sleepiness"`, `"needs_4_nights"`. These are internal identifiers. If `WeeklyReviewView` ever renders `result.reasonCode` directly, this is a critical UX bug. The audit flags this as a structural risk requiring a copy layer before any review screen is built.

**P1 — `compress` framing will feel punishing without intentional copy**: Even with friendly wrapper text, the concept of "your sleep window was reduced" feels like a setback. The entire weekly review UX must be built around the principle that any action — including compression — is evidence the therapy is working correctly.

**P1 — `hold` is the least motivating outcome**: 85–89% SE is the "gray zone" where the user is working hard but not earning a visible reward. This zone needs the most motivating copy — it's not a failure, it's the consolidation phase.

**P2 — `insufficientData` has no recovery pathway**: The engine returns this when fewer than 4 valid nights are logged. The UX must show not just the failure state but a concrete progress indicator.

### Recommendations

**Add a `userFacingCopy` computed layer** — either a static mapping on `TitrationAction` or resolved in `WeeklyReviewView`. Never expose `reasonCode` in UI. Suggested copy:

| Action | Headline | Body |
|---|---|---|
| `expand` | "Your sleep is growing" | "Your efficiency this week was [SE]%. We're adding 15 minutes to your sleep window. Keep going." |
| `hold` | "You're in the right zone" | "Your efficiency was [SE]% — right where we want it. Stay consistent this week." |
| `compress` | "Sharpening your sleep" | "Your efficiency was [SE]%. We're focusing your window to build stronger sleep pressure. This is the therapy working." |
| `safetyHold` | "Taking it easy this week" | "Your schedule stays the same while we make sure you're comfortable and safe." |
| `insufficientData` | "Almost there" | "Log [N] more nights this week to unlock your next adjustment. You've logged [logged]/4." |

**Use a visual metaphor, not a bar chart**: A simple moon-phase graphic — fuller for `expand`, steady for `hold`, slightly trimmed for `compress` — gives the user an emotional read before they read any copy. The actual window time change (+15 or -15 min) is secondary information, not the headline.

**Never lead with SE% in WeeklyReviewView**: "Your average sleep efficiency was 82%" as a headline activates clinical self-monitoring anxiety. Lead with the outcome ("Your sleep is sharpening"), then show the data as supporting evidence: "Sleep efficiency: 82% → building."

---

## 4. Visual Theme & Typography

### What's Working
The design system is internally consistent. WCAG compliance is well-considered. Dark mode surface `#07191D` is excellent for bedtime — deep, non-stimulating. White cards on `#ECFEFF` create clean visual separation. `CardStyle` and `PrimaryButtonStyle` are correctly implemented.

### Problems Found

**P1 — DESIGN.md and DesignSystem.swift conflict on display typography**

- `DESIGN.md` lines 173–175 specify `"System Serif 34/700"` for `headline-display`, `headline-lg`, `headline-md`
- `DesignSystem.swift` lines 70–72 implement `.system(.largeTitle, design: .rounded)` with an inline comment: "rounded — softer than serif, works in light and dark"

The implementation made the right call. Rounded is more legible in dark mode and more consistent with the wellness aesthetic — serif would read as medical/academic. DESIGN.md needs updating to reflect the actual implementation. This is a documentation bug, not a code bug.

**P1 — Cyan saturation may activate rather than calm at bedtime**: `#0891B2` (brand cyan) and the emerald CTA `#059669` are high-saturation, energetic colors. On a full-brightness display used at 10pm, these can feel alerting. The dark mode primary `#22D3EE` is even more saturated.

Recommendation — add an evening mode token layer, applied only to `DiaryEntryView`:

```swift
// In DesignSystem.swift or a new EveningTokens.swift
extension Color {
    static var eveningPrimary: Color {
        isEveningHour ? Color(light: "#6B7BB3", dark: "#8B8FCE") : .brand
    }
    static var eveningAction: Color {
        isEveningHour ? Color(light: "#4A7C6B", dark: "#68A98C") : .brandAction
    }
    private static var isEveningHour: Bool {
        let h = Calendar.current.component(.hour, from: Date())
        return h >= 21 || h < 7
    }
}
```

Apply `eveningPrimary` and `eveningAction` in `DiaryEntryView` only. Dashboard and onboarding retain the standard brand palette.

**P2 — No warm surface option for bedtime context**: The app background is `#ECFEFF` (cool cyan-white) in all contexts. Bedtime logging would benefit from a warmer, lower-stimulation surface. Consider a secondary surface token:

```swift
static let sleepSurface = Color(light: "#F5F0EC", dark: "#0F1914")  // warm ivory / dark forest
```

Apply as the `ZStack` background in `DiaryEntryView` for current-night entries (not historical edits). No redesign required — one background color swap on one view.

**P3 — No contextual feedback on SE at logging time**: The diary form does not show sleep efficiency to the user while they log. This is correct — displaying SE during input would increase performance anxiety. However, a brief SE reveal *after* saving (as part of the transient success overlay) could be a positive reward: "Logged · Last 7 nights: 87% SE" fades in with the checkmark. This frames SE as a weekly trend rather than a daily grade.

---

## Priority Matrix

| Finding | File | Impact | Effort | Priority |
|---|---|---|---|---|
| SOL/WASO slider tint (amber → brand w/ threshold) | `DiaryEntryView.swift:479` | High — eliminates daily anxiety signal | 15 min | P0 |
| Titration copy layer before WeeklyReviewView is built | New / `CBTIEngine.swift` | High — motivation & trust | 2 hr | P0 |
| Stepped onboarding wizard | `ScreeningView.swift` | High — cognitive load | 1 day | P1 |
| Replace save modal with transient animation | `DiaryEntryView.swift` | Medium — logging friction | 2 hr | P1 |
| Progressive clinical note disclosure | `ScreeningView.swift` | Medium — cognitive load | 1 hr | P1 |
| Move safety toggle to collapsed extras section | `DiaryEntryView.swift` | Medium — deficit framing | 1 hr | P1 |
| Evening color mode tokens (DiaryEntryView only) | `DesignSystem.swift` | Medium — circadian alignment | 3 hr | P2 |
| Fix DESIGN.md typography spec to match code | `DESIGN.md` | Low — docs alignment | 30 min | P2 |
| HealthKit auto-trigger on permission | `DiaryEntryView.swift` | Low-Medium | 1 hr | P2 |
| Haptic feedback on dial snap | `SleepDialView.swift` | Low-Medium — tactile delight | 30 min | P2 |
| SE reveal in post-save overlay | `DiaryEntryView.swift` | Low — positive reinforcement | 1 hr | P2 |
| Warm sleep surface token | `DesignSystem.swift` | Low | 30 min | P3 |
| WASO gap positioning (65% vs 50%) | `SleepDialView.swift DialCanvas` | Low — accuracy | 30 min | P3 |

---

## Quick Wins (Isolated, Shippable Today)

### 1. Fix SOL/WASO slider tint — `DiaryEntryView.swift`
Add `warningThreshold: Int = Int.max` to `MinuteSlider`. Compute tint from `value > threshold`. Call with `warningThreshold: 30` (SOL) and `warningThreshold: 45` (WASO) at callsites. Removes permanent amber from the daily logging experience.

### 2. Replace "Entry Saved" alert with transient overlay — `DiaryEntryView.swift`
Convert `.alert("Entry Saved")` to a 1.5-second `.overlay` with `checkmark.circle.fill` icon + "Logged" label, then auto-dismiss and auto-reset. Eliminates the "OK" tap after every log.

### 3. Collapse safety toggle by default — `DiaryEntryView.swift`
Wrap `safetyCard` in an `@State private var showExtras = false` disclosure. Add a chevron-labeled text button below `notesCard`. Common case (no safety concern) becomes zero-friction; rare case is still accessible.

### 4. Add haptic to dial — `SleepDialView.swift`
In `snap(binding:to:diameter:)`, after setting `binding.wrappedValue`:
```swift
UIImpactFeedbackGenerator(style: .light).impactOccurred()
```
Makes every 5-minute snap feel satisfying and confirms accuracy without any visual change.

### 5. Update DESIGN.md typography roles — `DESIGN.md`
Change lines 173–175 to reflect the actual implementation (Rounded for all display headings, not Serif). Prevents future developer confusion about the canonical type spec.

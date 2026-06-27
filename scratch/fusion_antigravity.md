# Antigravity UI/UX Audit Plan: SleepApp

This audit examines the Sleep App codebase under the lens of **human psychology (habit formation, sleep anxiety, reactance)**, **cognition (reducing interaction friction, memory load)**, and **affect (calming emotional design, building clinical trust)**.

---

## 1. Onboarding & Screening (`ScreeningView.swift`)

### A. Cognitive Friction & Visual Fatigue (The "Checklist" Problem)
* **Current State:** The screening screen lists 12 questions (`STOP-BANG` + 4 Health Warnings) as list-style diagnostic cards with toggles on a single scrolling page. 
* **Friction Analysis:** 
  - **Decision Fatigue:** Presenting all 12 toggles simultaneously triggers cognitive overload. Insomniac users seeking relief want instant value; a long medical intake form at first launch creates a high bounce rate.
  - **Text Density:** Each card displays a question and a multi-line clinical explanation in caption text, forcing the user to read over 300 words before pressing the CTA.
* **Proposed UX Audit Changes:**
  - **Progressive Disclosure:** Chunk the onboarding into a 3-step wizard layout (Step 1: Sleep Apnea Risks; Step 2: Health Warnings; Step 3: Confirmation).
  - **Explain the "Why" (Affect & Trust):** Keep clinical notes hidden behind a small info icon `(i)` or expand them dynamically only when a user taps a question. This reduces visual noise while maintaining clinical transparency.
  - **Dynamic HealthKit Autofill:** For BANG metrics (Age, Sex assigned at birth, BMI), check if we can query HealthKit immediately during onboarding rather than asking the user to manually compute or select them.

---

## 2. Daily Logging (`DiaryEntryView.swift` & `SleepDialView.swift`)

### A. Motor and Input Friction (The Sleep Dial Interaction)
* **Current State:** The user drags a Moon handle (bedtime) and a Sun handle (wake time) on a 24h circular track. Inside the wedge, the canvas draws SOL (Sleep Onset Latency) and WASO (Wake After Sleep Onset) as gaps. However, to input SOL and WASO, the user must scroll down to adjust two separate horizontal sliders.
* **Friction Analysis:**
  - **Disconnected Mental Model:** The dial displays SOL and WASO visually, but the inputs are disconnected from the canvas. The user must touch multiple, disparate controls to log one night of sleep.
  - **Groggy Usability:** In the morning, users have high sleep inertia (grogginess). Dragging fine handles on a circular track requires high motor precision, which can be frustrating.
* **Proposed UX Audit Changes:**
  - **Unified Dial Interaction:** Allow users to adjust SOL and WASO by dragging segment boundaries directly on the circular dial canvas, rather than scrolling down to adjust separate sliders.
  - **Haptic Detents:** Implement iOS system haptics (`UIImpactFeedbackGenerator(style: .light)`) as the handles pass hour ticks, creating a premium, tactile physical feel that reduces reliance on visual precision.
  - **Default Smart Defaults:** Auto-fill the dial with the user's active sleep window schedule. This lets them simply tap "Save Entry" if they slept on schedule, reducing daily interaction to a single tap.

### B. Sleep Performance Anxiety (Affect & Stress Management)
* **Current State:** The dashboard and logging view display Sleep Efficiency (SE%) with semantic colors (Green for >= 90%, Amber for 85–89%, Red for < 85%) and labels like `↓ Compress` or `→ Hold`.
* **Psychological Analysis:**
  - **Anxiety Loop:** Insomnia is heavily driven by sleep effort and anxiety. Showing a sleep-deprived user a **Red 76% Sleep Efficiency** score with a downward arrow acts as a visual penalty, exacerbating bed-associated anxiety.
  - **Loss Aversion:** Framing a lower score as a "failure" makes the daily logging habit feel punitive.
* **Proposed UX Audit Changes:**
  - **Refined Nomenclature:** Rename "↓ Compress" to "Consolidating Sleep" or "Sleep Training Mode." Rename "Sleep Efficiency" to a positive term like "Sleep Consolidation Ratio" or "Sleep Restorative Window."
  - **Tonal Color Palette:** Eliminate harsh red alert colors for low sleep efficiency on the main dashboard. Instead, use soft, calming, non-judgmental monochromatic tones (e.g., deep space teal to amber) that indicate "focus" rather than "failure."

---

## 3. Weekly Review & Sleep Titration (`WeeklyReviewView.swift` & `CBTIEngine.swift`)

### A. Psychological Reactance (The Frustration of Bed Restriction)
* **Current State:** If a user has a weekly sleep efficiency under 85%, the titration engine compresses their sleep window by 15 minutes.
* **Psychological Analysis:**
  - **Reactance Theory:** Being told they are allowed *less* sleep is highly counterintuitive and frustrating to a tired user, leading to a high risk of app abandonment.
  - **Adherence Failure:** If they feel restricted, they are likely to ignore the app's schedule and log false data to get their time back.
* **Proposed UX Audit Changes:**
  - **Psychoeducational Reframing:** Introduce an interactive transition view before showing the new compressed schedule. This view must explain that a shorter window is a temporary "sleep vaccine" designed to build up their "sleep drive," making sleep deeper and faster.
  - **Empowerment Choice:** Instead of automatically enforcing the compressed schedule, present it as a clinical recommendation with an interactive toggle: "Accept Clinical Recommendation" vs "Maintain Current Schedule (Extend Trial by 3 Days)." This gives the user agency, reducing reactance.
  - **Celebrate Safety Holds:** When a safety hold is active (e.g., because they marked "felt unsafe due to sleepiness"), present it as a protective measure: *"Safety First: We've locked your schedule to keep you alert and safe during the day. Let's focus on stability this week."*

---

## 4. Visual Design & Circadian Affect (`DesignSystem.swift` & `DESIGN.md`)

### A. Light Emission & Winding Down
* **Current State:** The app uses cool primary cyan (`#0891B2` / `#0EA5E9`) and surface tints.
* **Affect & Circadian Science Analysis:**
  - **Blue-Light Stimulus:** Cool cyan and teal tones are highly energizing because they mimic daylight, which suppresses melatonin. Logging sleep on a bright cyan screen right before lights-out interferes with sleep onset.
* **Proposed UX Audit Changes:**
  - **"Circadian Wind-Down" Mode:** Transition the UI automatically to an ultra-warm amber/red theme (melatonin-friendly, zero cool hues) when the current time is within 2 hours of their scheduled bedtime.
  - **Dimmer Surface Cards:** In Dark Mode, reduce the background card opacity and contrast further so that the screen emits minimal light in a dark bedroom.

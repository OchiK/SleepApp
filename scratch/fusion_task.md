# Task: Sleep App UI/UX Audit Plan for Zero Friction & Sustainable Long-Term Engagement

## Objective
Plan a comprehensive UI/UX audit of our SwiftUI-based CBT-I (Cognitive Behavioral Therapy for Insomnia) Sleep Tracker App. The design goal is to create an experience with **zero friction** for users (especially when sleep-deprived) and to establish a product they can and want to continue using for a long time (sustainability/habit formation). 

The audit must integrate:
1. **Human Psychology & Habit Loops (Behavioral Science):** Fostering intrinsic motivation, avoiding sleep performance anxiety, and strengthening the bedtime/morning habit loop.
2. **Cognitive Load & Affective Design (Cognition/Affect):** Minimizing decision fatigue, styling for a calming emotional state, and establishing clinical trust without overwhelming patients.
3. **Core App Interactions:** Auditing the onboarding diagnostic screening, the circular daily sleep logging dial, the weekly clinical review titration, and the educational curriculum (Sleep School).

## Codebase Context
The Sleep App is built using SwiftUI, SwiftData, and standard iOS components. Key styling rules are located in `DESIGN.md`.

### Core Files
1. **Design Tokens:** `SleepApp/Features/Common/DesignSystem.swift` (defines colors, spacing, card style, buttons, typography using Rounded and Monospaced fonts).
2. **Design Specifications:** `DESIGN.md` (specifies slate-blue/cyan theme, typography roles, and elevation/shape rules).
3. **App Entry & Navigation:** `SleepApp/App/SleepApp.swift` (manages SwiftData container, local notifications scheduling, and RootView routing).
4. **Onboarding Screening:** `SleepApp/Features/Onboarding/ScreeningView.swift` (uses a 8-point STOP-BANG apnea screening and checks contraindications like bipolar/seizures).
5. **Sleep Dial Interaction:** `SleepApp/Features/Diary/SleepDialView.swift` (custom circular 24h dial with bedtime/wake handles and awake segment gaps).
6. **Sleep Log Form:** `SleepApp/Features/Diary/DiaryEntryView.swift` (integrates the sleep dial, Apple Health auto-fill, sliders for latency/WASO, ratings, safety, and notes).
7. **Dashboard:** `SleepApp/Features/Dashboard/DashboardView.swift` (displays current schedule, average sleep efficiency status, chart, Sleep School card, and AI sleep analyst prompt generator).
8. **Clinical Titration Rules:** `SleepApp/Domain/Treatment/CBTIEngine.swift` (calculates weekly titration: expand window by +15m if Sleep Efficiency >= 90%, hold, or compress by -15m if SE < 85%, enforcing safety holds for daytime sleepiness or high risk).
9. **Psychoeducation:** `SleepApp/Features/Education/SleepSchoolView.swift` (5-lesson CBT-I curriculum readers with citation highlights).

## Requirements for the Audit Plan
Your audit plan should analyze the following areas:
1. **Onboarding & Screening (ScreeningView):** How to reduce the cognitive friction of answering multiple clinical questions during initial launch while keeping risk assessment clinically valid.
2. **Daily Logging (DiaryEntryView & SleepDialView):** How to make daily sleep logging feel effortless, rewarding, and less clinical. Address how to present sleep metrics (like sleep efficiency) in a way that reduces sleep performance anxiety.
3. **Weekly Review & Sleep Titration (WeeklyReviewView & CBTIEngine):** How to deliver titration decisions (e.g., sleep compression / window reductions) which might feel disappointing or frustrating, in a way that maintains safety, motivation, and trust.
4. **Visual Theme & Typography (DesignSystem & DESIGN.md):** Critique of the slate-blue/cyan palette and rounded/monospaced fonts. Recommend sensory/affective improvements suitable for evening wind-downs and morning reviews.

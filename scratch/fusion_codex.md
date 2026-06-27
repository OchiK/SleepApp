# Sleep App UI/UX Audit Plan: Zero Friction, Low Anxiety, Long-Term Engagement

## 1. Audit outcome and design principles

The audit should produce a clinically safe, testable redesign backlog—not a cosmetic critique. Its target experience is:

- **Morning:** open from a reminder, confirm a mostly prefilled night, answer only what the app cannot infer, and finish in under 30 seconds.
- **Evening:** see one calm, actionable schedule cue without being invited to monitor or optimize sleep in bed.
- **Weekly:** understand the recommendation, its evidence, and its safety limits without feeling judged by a score.
- **Over time:** depend less on the app as CBT-I skills become internalized. Sustainable engagement here means treatment adherence and durable skills, not maximizing screen time or streaks.

Four principles should govern every recommendation:

1. **Make the next action obvious.** One primary action per state; defaults and progressive disclosure do the rest.
2. **Reward the process, not the sleep outcome.** Reinforce logging, following the agreed wake time, and learning. Never reward “good sleep,” high efficiency, or a perfect streak.
3. **Use neutral, non-evaluative language.** Sleep data are signals for adjusting treatment, not grades or personal achievements.
4. **Preserve clinical guardrails.** Presentation and workflow can change quickly; screening wording, scoring, minimum windows, and titration thresholds change only with clinical review and validation.

## 2. What the code already tells us

The first pass should validate these code-grounded hypotheses:

| Area | Current implementation | Likely risk | Audit hypothesis |
|---|---|---|---|
| Screening | Twelve Boolean toggles default to `false`; all questions, clinical notes, live score, and warnings appear in one long scroll | An untouched item is indistinguishable from an explicit “No”; live scoring and dense explanations increase load and anxiety | Explicit Yes/No answers, chunked pages, and optional “Why we ask” disclosures improve completion and answer confidence without changing STOP-BANG logic |
| Screening result | Live “Low / Intermediate / High” gauge and duplicate physician warnings/alert | Users may self-diagnose, optimize answers, or interpret “low” as clearance; high-risk users can continue through a caution alert | Reveal a plain-language next step after all required answers; make unsafe continuation rules a clinician-approved policy decision |
| Daily log | Health auto-fill plus a long form containing dial, four date/time endpoints, two sliders, awakening count, two ratings, safety, and notes | High recall burden and decision fatigue; users may abandon or estimate mechanically | A prefilled “confirm last night” summary with exception editing cuts median completion time below 30 seconds |
| Circular dial | Two 44-pt drag handles snap to five minutes; no haptics, VoiceOver adjustment action, keyboard/direct-entry alternative, or explicit drag affordance beyond copy | Precision and discoverability problems, especially with tremor, low vision, fatigue, and crossing midnight | Coarse drag plus haptics and tappable time fields is faster and more accessible than drag-only control |
| Metrics | Dashboard calls sleep efficiency “7-Day Avg Sleep Quality,” displays a large percentage, red/amber/green status, and “Expand / Hold / Compress” | Conflates a clinical ratio with sleep quality and turns thresholds into a performance score | “Window fit” plus an optional details disclosure reduces anxiety while preserving informed consent |
| Weekly review | “excellent / acceptable / low,” downward red icon for compression, and immediate “Apply This Schedule” | Compression may feel like punishment or failure; rationale and reversibility are thin | Neutral “small adjustment” framing with what/why/safety/choice improves trust and acceptance |
| Safety hold | Engine correctly takes precedence over data sufficiency and holds for contraindications or any unsafe-sleepiness report | UI uses alarm-heavy red and gives broad advice but no structured next step | A calm safety state with a specific action pathway improves comprehension without weakening urgency |
| Sleep School | Five sequentially locked, text-heavy lessons; completion is “Mark as Read” | Extrinsic completion can replace skill use; lessons are detached from the moment a skill is needed | Two-minute, context-triggered lessons with one practice action improve recall and treatment adherence |
| Visual system | `DESIGN.md` front matter says rounded headings, its typography table says serif, while `DesignSystem.swift` implements rounded under `serif*` helper names | Documentation drift and inconsistent intent; future regressions likely | One canonical semantic type scale and snapshot/accessibility tests reduce inconsistency |
| Navigation/reminders | Five tabs; notification permission is requested when the main tabs first appear | Choice overload and an uncontextualized system prompt can reduce permission acceptance | A Today-centered information architecture and just-in-time reminder setup reduce navigation and permission friction |

## 3. Audit method

### Phase A — Baseline and clinical inventory (week 1)

1. Map the end-to-end journey and every state: first launch, incomplete screening, risk flagged, first diary, Health permission denied/no data, edit, invalid entry, fewer than four valid nights, expand/hold/compress, safety hold, minimum-floor hold, lesson locked/completed, notification denied, Dynamic Type, VoiceOver, Reduce Motion, dark mode, and localization.
2. Build a screen/state inventory from the listed SwiftUI views and trace data into `CBTIEngine`. Mark each field as required for clinical calculation, required for safety, optional context, or derivable. Anything outside the first two groups is a candidate for deferral or removal from the default flow.
3. Run a heuristic review using cognitive load, error prevention/recovery, accessibility, affective tone, informed consent, and clinical trust. Record each issue with screen, state, severity, evidence, affected users, and proposed experiment.
4. Ask a CBT-I clinician to sign off on the invariant layer: validated screening wording/scoring, contraindications, the four-valid-night rule, thresholds (≥90%, 85–90%, <85%), 15-minute steps, and 5-/6-hour floors. Product design must not silently reinterpret these.
5. Add privacy review to the audit, especially the external “AI Sleep Analyst” prompt. Confirm exactly which health/clinical fields leave the device, present a preview and explicit consent, and ensure the feature never competes with the primary care task.

### Phase B — Research with users (weeks 1–2)

Recruit 12–16 participants across early and later CBT-I stages, intentionally including older adults, low digital confidence, insomnia-related anxiety, VoiceOver/large-text users, and people who have abandoned a health tracker. Exclude or clinically supervise risky research scenarios.

Use moderated think-aloud sessions at realistic times: a simulated tired morning and an evening wind-down. Test first launch, manual and Health-prefilled logging, correcting an overnight window, receiving a compression recommendation, responding to a safety hold, and finding a relevant lesson. Follow with a 7–14 day diary study to catch novelty effects and missed-day recovery.

Measure:

- task success, time, taps, edits, backtracks, validation errors, and abandonment;
- Single Ease Question after each task and a short trust/comprehension check;
- whether users can explain what sleep efficiency means, why the schedule changed, and what a safety hold requires;
- momentary anxiety before and after metric/review screens;
- logging completion and reminder-to-log latency over the diary study;
- qualitative language such as “failed,” “punished,” “watched,” “reassured,” or “in control.”

Instrument event funnels with no free-text notes or sensitive answers in analytics. Capture states such as `log_started`, `prefill_available`, `field_edited`, `log_saved`, `review_viewed`, `recommendation_understood`, and `schedule_applied`; use coarse timing and data minimization.

### Phase C — Prototype and compare (weeks 2–3)

Build low- and high-fidelity prototypes for two flows rather than isolated screens. Compare the current design with the proposed “Confirm last night” diary and “Guided weekly decision” review. Use counterbalanced tests to limit order effects. Include failure and accessibility states, not only the happy path.

### Phase D — Prioritize and validate (week 4)

Rank findings by **clinical/safety risk × frequency × friction/anxiety × implementation confidence**. A suggested order is:

- **P0:** distinguish unanswered screening items; ensure every required answer is explicit; audit safe continuation; accessible alternative to the dial; clear safety-hold action.
- **P1:** fast diary confirmation, neutral metric language, revised weekly-review framing, contextual notification request.
- **P2:** Today-centered navigation, contextual micro-lessons, theme/type cleanup, personalized reminder timing.
- **P3:** delight and motion polish after Reduce Motion and accessibility behavior are verified.

## 4. Interaction redesigns to test

### Onboarding and screening

Use a short introduction that answers three questions: why this is needed, how long it takes, and where data stay. Then use three small steps: breathing risk, health/safety, and result. Show “2 of 3” rather than a percentage score.

Each required item should use an explicit Yes/No segmented choice with no default selection. Disable Continue until every visible required item has an answer, and provide a concise inline message for omissions. This fixes the current Boolean ambiguity. Keep validated question wording intact; move the current explanatory paragraphs behind a consistent “Why we ask” disclosure so help is available without dominating the scan path. Support Back without losing answers and save progress locally.

Do not show the live STOP-BANG number while the user is answering. At completion, present the outcome as an action:

- “You can continue with the standard program.”
- “Before sleep-window changes, talk with a clinician.”

Avoid “passed/failed.” Show the raw score only under “Clinical details.” For a flagged result, state which class of response triggered the guardrail, what the app will and will not do, and the next step. Whether the user may proceed into sleep restriction after a contraindication must be explicitly approved by the clinical owner; an “I understand—continue” alert is not sufficient evidence of informed consent by itself.

Acceptance criteria: 100% of stored profiles contain explicit answers to all required items; no participant mistakes an untouched item for “No”; ≥90% correctly state their next step; median completion ≤2 minutes without a decline in answer accuracy.

### Daily logging and the circular dial

Make the default flow a single summary card:

> Good morning. Here’s what we have for last night.  
> In bed 11:10 PM · Lights out 11:30 PM · Up 6:30 AM  
> **Looks right** &nbsp;&nbsp; Edit

Prefill from the previous schedule and, with permission, Apple Health. Clearly label provenance (“From Apple Health” / “From your usual schedule”) and never imply sensor estimates are exact. Ask only missing treatment-critical fields. Put satisfaction, awakening count, and notes behind “Add details” unless the clinical team confirms they are required. Keep the unsafe-sleepiness question visible and plainly worded because it changes treatment safety.

For editing, retain the dial as a visual overview but add tappable Lights Out and Out of Bed time buttons that open native pickers. Increase effective handle targets beyond 44 pt, add selection haptics at 15-minute major increments, preserve the current five-minute granularity for fine adjustment, and announce the selected time and resulting duration. Add VoiceOver adjustable actions, a non-gesture path, clear focus order, and labels that say which night/date an endpoint belongs to. Test DST and midnight crossing explicitly.

Do not show sleep efficiency immediately after every save. Confirmation should reward the behavior: “Logged. That’s enough for today.” Use a subtle check transition, no confetti, streak threat, or red score. Allow a missed day to be entered later with neutral recovery copy. Replace the extra saved alert/OK tap with inline confirmation and automatic return to Today.

Acceptance criteria: ≥90% unassisted completion; median Health-prefilled log ≤20 seconds and manual log ≤45 seconds; ≤5% time/date correction errors; complete VoiceOver operation without drag; no material rise in post-task anxiety.

### Weekly review and titration

Reorder the screen around a guided decision:

1. **What we noticed:** “Four nights gave us enough information this week.”
2. **What changes:** “Try a 15-minute smaller sleep window this week,” showing old and new times side by side.
3. **Why:** “Your recent pattern suggests less time awake in bed may help strengthen sleep.” Put the exact average and threshold under “See clinical details.”
4. **Safety and choice:** show the minimum window, wake-time control, what to do if sleepiness feels unsafe, and a clear acknowledgement before applying.
5. **Follow-up:** “We’ll check again in seven days; you can pause and contact your clinician.”

Rename user-facing actions to remove vertical success/failure metaphors:

- `expand` → “Add 15 minutes”
- `hold` → “Keep this schedule”
- `compress` → “Try 15 minutes less”
- `safetyHold` → “Pause changes for safety”
- `insufficientData` → “Keep logging—need N more nights”

Use one calm brand/neutral treatment for all normal titration outcomes. Reserve red for immediate danger or failed saving, not a clinically expected compression. Replace “excellent / acceptable / low” with descriptive ranges such as “more time asleep while in bed” and “more time awake while in bed,” subject to clinician copy review. The engine may remain deterministic and unchanged during the presentation experiment; log `reasonCode` for auditability but translate it through clinician-approved copy.

Safety holds should interrupt application, name the reported concern without blame, keep the current schedule unchanged, and offer the appropriate next action (contact clinician, review safety guidance, or emergency direction if clinically specified). Do not use a generic apply button for a no-change safety state.

Acceptance criteria: ≥90% correctly explain the change and its rationale; ≥95% identify the unsafe-sleepiness action; recommendation acceptance does not fall while anxiety scores improve; no schedule can be applied below the engine floor or during a disallowed clinical state.

### Sleep School and habit formation

Attach learning to a cue and an action rather than a five-item completion ladder. Offer one two-minute lesson after a log or review when it explains the next treatment step; never prompt lessons at bedtime. Start each lesson with “Why this matters today,” then one idea, one example, and one small practice. Keep references available under a disclosure to preserve clinical trust without making every lesson read like a paper.

Replace hard sequential locks with “Recommended next”; autonomy supports intrinsic motivation, and users may need a later topic now. Replace “Mark as Read” with a meaningful action such as “I’ll try this today,” while allowing “Save for later.” Use retrieval prompts in the next relevant check-in rather than points, badges, or punitive streaks.

Measure lesson usefulness, practice selection, delayed recall, and treatment adherence—not minutes in app or lesson-completion rate alone.

## 5. Affective design, color, and typography

The cyan/slate foundation communicates cleanliness and trust, but the light background (`#ECFEFF`) and saturated cyan/emerald accents can feel bright and energetic during evening use. The dark palette is calmer, but very luminous cyan on deep teal can still create visual buzz. Test—not assume—a time-aware presentation:

- **Morning:** a low-chroma mist/blue surface with restrained cyan for interaction.
- **Evening:** a warmer, dimmer navy/ink surface with muted blue-violet accents; no automatic appearance switch that surprises users. Offer a setting or follow system appearance.
- Keep semantic meaning independent of hue through icons and text. Preserve contrast in both modes, including increased contrast, color filters, and grayscale.
- Reduce ubiquitous shadows and white-card repetition in long forms. Group related content with spacing and subtle tonal surfaces; reserve elevation for actionable layers.
- Avoid decorative glow and prolonged animation. Use 150–250 ms opacity/position transitions and honor Reduce Motion.

The rounded system face is friendly and legible for controls and body copy, while monospaced digits help time alignment. However, large monospaced percentages look instrument-like and amplify score salience. Use monospaced digits for editable times and compact tables, not as a default emotional focal point. Use proportional system digits for explanatory summaries. Keep semantic Dynamic Type styles, allow multiline labels, and test through AX5 rather than relying on `minimumScaleFactor` to shrink critical data.

Resolve the specification drift: `DESIGN.md` alternates between rounded and serif heading guidance, while `serifDisplay/Title` actually return rounded fonts. Rename helpers by semantic role (`screenTitle`, `sectionTitle`, `body`, `dataTime`) and make one source canonical. Add UI snapshots for light/dark, common Dynamic Type sizes, Bold Text, Increase Contrast, and Reduce Transparency.

## 6. Proposed product structure and habit loop

Test replacing five equal tabs with a **Today** home that adapts to the moment:

- Morning: “Log last night” → fast confirmation → calm closure.
- Daytime: one optional skill/practice and safety check when relevant.
- Evening: today’s fixed wake/bed window, with no analytics rabbit hole.
- Weekly: review appears only when ready and shows how many more valid nights are needed otherwise.

Keep History, Learn, and Settings as secondary destinations. Request notification permission only after explaining the benefit and letting the user choose a morning time; then trigger the iOS prompt. Use identity-neutral copy (“Would a reminder help?”), make reminders easy to change, and suppress them after a completed log.

The intended loop is:

**Cue:** chosen morning reminder or first morning open → **Routine:** confirm/correct last night → **Immediate reward:** relief and a clear “done” state → **Investment:** enough trustworthy data for a weekly adjustment → **Long-term reward:** greater confidence using CBT-I skills with less app dependence.

## 7. Success metrics and guardrails

Set baselines before redesign and segment by prefill availability, accessibility settings, treatment week, and risk state.

Primary outcomes:

- screening completion with explicit, valid responses;
- diary completion on intended mornings, median completion time, and seven-day retention;
- proportion of weeks with ≥4 valid nights;
- weekly-review comprehension and safe schedule application;
- curriculum practice uptake and self-efficacy;
- declining interaction burden over later treatment weeks without declining adherence.

Guardrails:

- unsafe-sleepiness reporting must not decrease after wording changes;
- no increase in invalid dates, duplicate wake days, false Health assumptions, or minimum-floor violations;
- no increase in sleep-related anxiety, compulsive checking, notification opt-out, or clinician-support requests caused by unclear recommendations;
- accessibility task completion must be equivalent, not merely technically compliant;
- do not optimize retention by withholding clinical details, using streak loss, or encouraging bedtime screen use.

Launch changes behind feature flags in this order: screening correctness and safety, diary friction, metric language, weekly framing, then information architecture and education. Review qualitative feedback and safety events weekly during rollout. Any change to `CBTIEngine`, screening scoring, contraindication behavior, or clinical thresholds requires clinician approval, regression tests at 84.9/85.0/89.9/90.0%, floor-boundary tests, and a documented rationale.

## 8. Deliverables

The audit should end with:

1. a state-by-state journey map and clinical field inventory;
2. a severity-ranked findings repository with screenshots and code references;
3. tested prototypes for screening, fast diary, dial alternatives, and weekly review;
4. clinician-approved content guidelines and a reason-code-to-copy matrix;
5. accessibility and edge-case test scripts;
6. an analytics specification with privacy review;
7. a phased SwiftUI implementation backlog with acceptance criteria and regression tests;
8. a revised, internally consistent `DESIGN.md` proposal.

The decisive product shift is from **“measure and grade my sleep”** to **“help me complete one safe CBT-I action with as little effort as possible.”** That framing protects intrinsic motivation, reduces performance anxiety, and makes long-term use sustainable precisely because the app knows when to get out of the way.

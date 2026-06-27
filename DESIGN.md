---
colors:
  light:
    primary: "#0891B2"        # Brand cyan
    secondary: "#059669"      # Emerald CTA / Progress
    tertiary: "#0E7490"       # Press states
    neutral: "#64748B"        # Slate text
    surface: "#ECFEFF"        # Light cyan app background
    card-bg: "#FFFFFF"        # Card background
    text: "#0C1A1F"           # Dark text
    warning: "#B45309"        # Warning states
    error: "#B91C1C"          # Safety alerts
  dark:
    primary: "#0EA5E9"        # Aurora cyan
    secondary: "#10B981"      # Glow emerald CTA / Progress
    tertiary: "#0284C7"       # Press states
    neutral: "#94A3B8"        # Slate text
    surface: "#071619"        # Deep space-teal background
    card-bg: "#0B252A"        # Dim surface card background
    text: "#ECFEFF"           # Light text
    warning: "#F59E0B"        # Amber dawn
    error: "#EF4444"          # Red alert

spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  xxl: 32px

typography:
  headline-display:
    fontFamily: "System Rounded"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: "-0.02em"
  headline-lg:
    fontFamily: "System Rounded"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 1.2
  headline-md:
    fontFamily: "System Rounded"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 1.3
  body-lg:
    fontFamily: "System Default"
    fontSize: 17px
    fontWeight: 400
    lineHeight: 1.6
  body-md:
    fontFamily: "System Default"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 1.6
  body-sm:
    fontFamily: "System Default"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.5
  label-lg:
    fontFamily: "System Rounded"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 1.4
  label-md:
    fontFamily: "System Rounded"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 1.4
    letterSpacing: "0.04em"
  label-sm:
    fontFamily: "System Rounded"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "0.06em"

rounded:
  none: 0px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px

components:
  card:
    backgroundColor: "{colors.card-bg}"
    rounded: "{rounded.lg}"
    padding: 16px
  button-primary:
    backgroundColor: "{colors.secondary}"
    textColor: "{colors.card-bg}"
    rounded: "{rounded.lg}"
    padding: 16px
  button-secondary:
    backgroundColor: "{colors.card-bg}"
    textColor: "{colors.primary}"
    rounded: "{rounded.lg}"
    padding: 12px
  circadian-dial:
    type: "Interactive 24h Circular Dial"
    bedtimeHandle: "Moon icon, draggable"
    waketimeHandle: "Sun icon, draggable"
    sleepEfficiencyRing: "Fills segments, leaves gaps for awakenings"
  clinical-card:
    type: "Structured select card"
    backgroundColor: "{colors.card-bg}"
    title: "System Rounded Bold"
    subtitle: "System Default 13px explaining clinical relevance"
---

# Overview

The **Calm & Accessible** design system for the CBT-I Sleep App transforms a clinical utility into a premium wellness experience. The palette is rooted in cool cyan tones that evoke clarity, calm, and trust — qualities essential for a healthcare application that users interact with each morning and evening as part of their treatment.

All decisions are guided by two principles:
1. **Clinical authority** — the app dispenses evidence-based therapy, so the design must communicate reliability.
2. **Reduced cognitive load at bedtime** — users log data when tired. Every screen must feel effortless.

# Colors

## Brand Colors

| Token | Value | Usage |
|---|---|---|
| `primary` | `#0891B2` | Brand chrome, interactive controls, tint |
| `secondary` | `#059669` | CTAs, positive actions, "Expand" state |
| `tertiary` | `#0E7490` | Hover/pressed states, secondary actions |
| `surface` | `#ECFEFF` | Global app background |
| `on-surface` | `#0C1A1F` | All body text on the surface background |

## Semantic Colors

| Token | Value | Usage |
|---|---|---|
| `error` | `#B91C1C` | Physician alerts, contraindication banners |
| `warning` | `#B45309` | Safety hold banners, "Hold" state |
| `neutral` | `#64748B` | Secondary text, labels, captions |

## Containers

| Token | Value | Usage |
|---|---|---|
| `primary-container` | `#CFFAFE` | Metric tile backgrounds, informational chips |
| `secondary-container` | `#D1FAE5` | Expand recommendation highlights |
| `error-container` | `#FEE2E2` | Physician alert card backgrounds |

### Contrast Compliance

- `on-surface` (`#0C1A1F`) on `surface` (`#ECFEFF`): **≈ 17:1** — WCAG AAA ✓
- `primary` (`#0891B2`) on white (`#FFFFFF`): **≈ 3.2:1** — WCAG AA Large Text ✓ (use only for icons, decorative elements ≥18pt, and interactive controls — never for body text)
- `on-secondary` (`#001B12`) on `secondary` (`#059669`): **≈ 4.8:1** — WCAG AA ✓.
- `error` (`#B91C1C`) on `error-container` (`#FEE2E2`): **≈ 5.4:1** — WCAG AA ✓

# Typography

Apple native system fonts are used throughout — no custom font bundles — keeping the app lightweight and ensuring consistent rendering across all iOS versions and accessibility settings (Dynamic Type, Bold Text).

The SwiftUI implementation supplies dark appearance variants for surfaces, text, semantic colors, and containers. The hex values in this document are the canonical light appearance tokens.

## Scale

| Role | Token | Design | Notes |
|---|---|---|---|
| Screen titles | `headline-display` | System Rounded 34/700 | `.system(.largeTitle, design: .rounded)` |
| Section headers | `headline-lg` | System Rounded 28/600 | `.system(.title, design: .rounded)` |
| Card headers | `headline-md` | System Rounded 22/600 | `.system(.title2, design: .rounded)` |
| Body | `body-lg` | System Rounded 17/400 | `.system(.body, design: .rounded)` |
| Secondary body | `body-md` | System Rounded 15/400 | `.system(.subheadline, design: .rounded)` |
| Captions | `body-sm` | System Rounded 13/400 | `.system(.footnote, design: .rounded)` |
| Interactive labels | `label-lg` | System Rounded 15/600 | `.system(.subheadline, design: .rounded).bold()` |
| Category labels | `label-md` | System Rounded 13/500 | Uppercase, tracked |
| Micro labels | `label-sm` | System Rounded 11/500 | Metric unit labels |

## Rules

- Never use serif fonts for numeric readouts — monospaced digits (`.monospacedDigit()`) must use System Default design to preserve digit alignment.
- Scale titles use `headline-display`; tab titles, card headers use `headline-md`.
- All headings, body text, form labels, and interactive text use System Rounded. System Default is reserved for numeric readouts requiring `.monospacedDigit()` alignment.

# Layout

The global layout is a `ScrollView` with a `#ECFEFF` background, `16px` horizontal padding, and `16px` inter-card spacing.

## Grid

- **Margin**: 16px (`padding(.horizontal, 16)`)
- **Card gap**: 16px (`spacing: 16` in `VStack`)
- **Inner card padding**: 16px

## Breakpoints

This is a single-platform iOS phone app. No breakpoints are defined. Use `ViewThatFits(in: .horizontal)` for adaptive card contents.

# Elevation & Depth

Cards use a single-level shadow model. There is no nested elevation — all cards sit at the same level above the surface.

| Level | Shadow | Usage |
|---|---|---|
| Card | `shadowColor: .black.opacity(0.06), radius: 8, y: 2` | All content cards |
| Modal | `shadowColor: .black.opacity(0.12), radius: 16, y: 4` | Bottom sheets, alerts |

No blur-based glassmorphism — it conflicts with iOS Accessibility "Reduce Transparency" setting.

# Shapes

All interactive containers use `{rounded.lg}` (`16px`) corner radius for a consistent, soft appearance. Only micro UI elements (icon badges, legend dots) use `{rounded.full}`.

| Context | Radius Token | Value |
|---|---|---|
| Content cards | `rounded.lg` | 16px |
| Buttons | `rounded.lg` | 16px |
| Chips / badges | `rounded.md` | 12px |
| Input fields | `rounded.sm` | 8px |
| Icon dots | `rounded.full` | 9999px |

# Components

## Card

White background (`#FFFFFF`), `rounded.lg`, inner padding `16px`, card-level shadow. Used for all content sections across every screen.

## Button — Primary (CTA)

Emerald background (`{colors.secondary}`), deep-green label in `label-lg`, `rounded.lg`, full-width. Used for the single primary action per screen (e.g. "Complete Screening", "Save Entry", "Apply This Schedule").

## Button — Secondary

Light cyan background (`{colors.primary-container}`), cyan label (`{colors.primary}`), `rounded.lg`. Used for non-destructive secondary actions.

## Alert — Physician

Error-container background (`{colors.error-container}`), red border `1px solid {colors.error}`, error icon. Used exclusively for physician-consultation warnings.

## Metric Badge

`headline-md` monospaced digit in `{colors.tertiary}`, `primary-container` background, `rounded.md`. Used on the Dashboard for key numeric readouts (SE%, TST).

# Do's and Don'ts

## Do

- Use `on-surface` (`#0C1A1F`) for all body text — never use `primary` cyan as a text color for paragraphs.
- Always wrap card content in a `VStack` with consistent inner padding of `16px`.
- Use `label-md` (uppercase, tracked) for section category labels above cards.
- Apply `.monospacedDigit()` on all time and numeric displays to prevent layout jitter.
- Respect Dynamic Type — use semantic font styles (`.title`, `.body`) rather than fixed point sizes.

## Don't

- Don't use `primary` (`#0891B2`) as normal-weight body text — it fails WCAG AA at 15px/400.
- Don't use `Form` / `List` default iOS grey backgrounds — replace with explicit `ScrollView` + white cards.
- Don't bundle custom fonts — system serif and rounded are sufficient and load instantly.
- Don't apply blur effects or glassmorphism — they break under "Reduce Transparency" accessibility mode.
- Don't nest shadows — a card inside a card creates visual confusion; use tonal background differentiation instead.

import SwiftUI
import UIKit
import Observation

@Observable
final class CircadianPaletteMonitor {
    static let shared = CircadianPaletteMonitor()

    private(set) var isEvening = Color.isEvening()
    @ObservationIgnored private var boundaryTimer: Timer?

    private init() {
        scheduleNextBoundary()
    }

    deinit {
        boundaryTimer?.invalidate()
    }

    func refresh() {
        isEvening = Color.isEvening()
        scheduleNextBoundary()
    }

    private func scheduleNextBoundary() {
        boundaryTimer?.invalidate()

        let calendar = Calendar.current
        let nextBoundaryHour = isEvening ? 7 : 21
        guard let boundary = calendar.nextDate(
            after: Date(),
            matching: DateComponents(hour: nextBoundaryHour, minute: 0, second: 0),
            matchingPolicy: .nextTime
        ) else { return }

        let timer = Timer(fire: boundary, interval: 0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
        boundaryTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }
}

// MARK: - Color Tokens

extension Color {
    static func isEvening(at date: Date = Date()) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        return hour >= 21 || hour < 7
    }

    private static var isEveningHour: Bool {
        CircadianPaletteMonitor.shared.isEvening
    }

    // Brand
    static var brand: Color {
        isEveningHour
            ? Color(light: "#4E6697", dark: "#8FA3D2")
            : Color(light: "#0891B2", dark: "#22D3EE")
    }
    static var brandAction: Color {
        isEveningHour
            ? Color(light: "#3A725D", dark: "#60A786")
            : Color(light: "#059669", dark: "#34D399")
    }
    static let brandMid      = Color(light: "#0E7490", dark: "#67E8F9")
    static let onAction      = Color(light: "#001B12", dark: "#052E16")

    // Surface
    static var appBackground: Color {
        isEveningHour
            ? Color(light: "#F5F0EC", dark: "#081012")
            : Color(light: "#ECFEFF", dark: "#07191D")
    }
    static var cardSurface: Color {
        isEveningHour
            ? Color(light: "#FCFAF7", dark: "#0E1A1D")
            : Color(light: "#FFFFFF", dark: "#102A30")
    }

    // Semantic
    static let seError       = Color(light: "#B91C1C", dark: "#FCA5A5")
    static let seWarning     = Color(light: "#B45309", dark: "#FCD34D")
    static let seNeutral     = Color(light: "#64748B", dark: "#94A3B8")

    // Containers
    static var primaryContainer: Color {
        isEveningHour
            ? Color(light: "#EADFD5", dark: "#182C31")
            : Color(light: "#CFFAFE", dark: "#164E63")
    }
    static let secondaryContainer = Color(light: "#D1FAE5", dark: "#064E3B")
    static let errorContainer     = Color(light: "#FEE2E2", dark: "#4C1616")
    static let warningContainer   = Color(light: "#FEF3C7", dark: "#4A2C08")

    // Text on appBackground (17:1 – WCAG AAA)
    static var onSurface: Color {
        isEveningHour
            ? Color(light: "#1F150C", dark: "#EADFD5")
            : Color(light: "#0C1A1F", dark: "#ECFEFF")
    }

    private init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let rgb = UInt64(hex, radix: 16) ?? 0
        self.init(
            red:   Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8)  & 0xFF) / 255,
            blue:  Double( rgb        & 0xFF) / 255
        )
    }

    private init(light: String, dark: String) {
        self.init(uiColor: UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }
}

// MARK: - Layout Tokens

enum DesignSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum DesignRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
}

// MARK: - Typography Helpers

extension Font {
    // Display headings (rounded — softer than serif, works in light and dark)
    static func serifDisplay() -> Font  { .system(.largeTitle,   design: .rounded).weight(.bold) }
    static func serifTitle()   -> Font  { .system(.title,        design: .rounded).weight(.semibold) }
    static func serifTitle2()  -> Font  { .system(.title2,       design: .rounded).weight(.semibold) }

    // Default-design data faces keep numeric readouts calm and stable.
    static func dataDisplay() -> Font { .system(.largeTitle, design: .default).weight(.bold).monospacedDigit() }
    static func dataTitle()   -> Font { .system(.title, design: .default).weight(.semibold).monospacedDigit() }
    static func dataTitle2()  -> Font { .system(.title2, design: .default).weight(.semibold).monospacedDigit() }

    // Rounded body
    static func roundedBody()       -> Font { .system(.body,        design: .rounded) }
    static func roundedSubhead()    -> Font { .system(.subheadline, design: .rounded) }
    static func roundedFootnote()   -> Font { .system(.footnote,    design: .rounded) }
    static func roundedCaption()    -> Font { .system(.caption,     design: .rounded) }
    static func roundedCaption2()   -> Font { .system(.caption2,    design: .rounded) }
    static func roundedLabel()      -> Font { .system(.subheadline, design: .rounded).weight(.semibold) }
}

// MARK: - View Modifiers

/// White card with 16-pt corner radius and subtle shadow.
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(DesignSpacing.lg)
            .background(Color.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DesignRadius.lg, style: .continuous))
            .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }
}

/// Emerald CTA button using the action token from DESIGN.md.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.roundedLabel())
            .foregroundStyle(Color.onAction)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.brandAction.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Uppercase category label (small, tracked, neutral).
struct SectionLabelStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.roundedCaption().weight(.medium))
            .foregroundStyle(Color.seNeutral)
            .textCase(.uppercase)
            .tracking(1.0)
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }

    func sectionLabelStyle() -> some View {
        modifier(SectionLabelStyle())
    }
}

// MARK: - Professional Review Card

struct ProfessionalReviewCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "cross.case.fill")
                .font(.title2)
                .foregroundStyle(Color.seError)
            VStack(alignment: .leading, spacing: 4) {
                Text("Consult a Healthcare Provider")
                    .font(.roundedLabel())
                    .foregroundStyle(Color.seError)
                Text("Your answers indicate that changing your sleep schedule may require guidance from a doctor. You can still use the sleep diary and self-help lessons, but schedule conditioning is disabled.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.onSurface.opacity(0.75))
            }
            Spacer()
        }
        .padding(16)
        .background(Color.errorContainer)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.seError.opacity(0.35), lineWidth: 1)
        )
    }
}

// MARK: - Safety Banner Card (shared across screens)

struct SafetyBannerView: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title2)
                .foregroundStyle(Color.seWarning)
            VStack(alignment: .leading, spacing: 2) {
                Text("Safety Warning Active")
                    .font(.roundedLabel())
                    .foregroundStyle(Color.seWarning)
                Text("The app will keep your current sleep window at the next check-in.")
                    .font(.roundedCaption())
                    .foregroundStyle(Color.onSurface.opacity(0.75))
            }
            Spacer()
        }
        .padding(16)
        .background(Color.warningContainer)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

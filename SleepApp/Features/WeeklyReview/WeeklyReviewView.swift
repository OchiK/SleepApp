import SwiftUI
import SwiftData

struct WeeklyReviewView: View {

    @Query(sort: \DiaryEntry.bedEntryAt, order: .reverse)
    private var allEntries: [DiaryEntry]

    @Query private var profiles: [ClinicalProfile]

    @Query(
        filter: #Predicate<CompressionPlan> { $0.statusRawValue == "active" },
        sort: \CompressionPlan.effectiveFrom,
        order: .reverse
    )
    private var activePlans: [CompressionPlan]

    @Environment(\.modelContext) private var modelContext

    @StateObject private var viewModel = WeeklyReviewViewModel()

    private var recentEntries: [DiaryEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let intervalStart = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        let intervalEnd = calendar.date(byAdding: .day, value: 1, to: today) ?? Date.distantFuture
        var seenWakeDays = Set<String>()
        return allEntries.filter { entry in
            entry.outOfBedAt >= intervalStart &&
            entry.outOfBedAt < intervalEnd &&
            seenWakeDays.insert(entry.wakeDayKey).inserted
        }
    }

    private var nonDeduplicatedRecentEntries: [DiaryEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let intervalStart = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        let intervalEnd = calendar.date(byAdding: .day, value: 1, to: today) ?? Date.distantFuture
        return allEntries.filter { entry in
            entry.outOfBedAt >= intervalStart &&
            entry.outOfBedAt < intervalEnd
        }
    }

    private var clinicalProfile: ClinicalProfile? { profiles.first }
    private var isTrackingOnly: Bool {
        guard let p = clinicalProfile else { return false }
        return p.isHighOSARisk || p.contraindicationsFlagged
    }
    private var priorWindow: Int { activePlans.first?.windowMinutes ?? 420 }
    private var fixedWakeMinuteOfDay: Int { activePlans.first?.fixedWakeMinuteOfDay ?? 360 }
    private var eligibleNightCount: Int {
        recentEntries.filter { DiaryValidation.isValid(entry: $0) }.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                Group {
                    if isTrackingOnly {
                        trackingOnlyView
                    } else if viewModel.isCalculating {
                        ProgressView("Calculating…")
                            .tint(Color.brand)
                    } else if let result = viewModel.titrationResult {
                        resultScrollView(result: result)
                    } else {
                        emptyStateView
                    }
                }
            }
            .navigationTitle("Weekly Review")
            .task { calculateRecommendation() }
            .onChange(of: allEntries) { _, _ in calculateRecommendation() }
            .onChange(of: activePlans.first?.windowMinutes) { _, _ in calculateRecommendation() }
            .onChange(of: activePlans.first?.id) { _, _ in calculateRecommendation() }
            .onChange(of: profiles.first?.updatedAt) { _, _ in calculateRecommendation() }
        }
    }

    // MARK: - Sub-views

    private var emptyStateView: some View {
        ContentUnavailableView(
            "Not Enough Data",
            systemImage: "moon.zzz",
            description: Text(LocalizedStringKey("Log at least 4 nights to receive your first recommendation."))
        )
    }

    private var trackingOnlyView: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Label("Schedule Conditioning Disabled", systemImage: "exclamationmark.triangle.fill")
                        .font(.roundedLabel())
                        .foregroundStyle(Color.seWarning)
                    Text("Based on your safety self-check, automated sleep schedule conditioning is not available. You can still use the sleep diary and the self-help lessons in Sleep School.")
                        .font(.roundedSubhead())
                        .foregroundStyle(Color.onSurface.opacity(0.75))
                    Text("Consult a healthcare provider to discuss whether a supervised sleep conditioning program is right for you.")
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.seNeutral)
                }
                .padding(16)
                .background(Color.warningContainer)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.seWarning.opacity(0.35), lineWidth: 1)
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 32)
        }
    }

    @ViewBuilder
    private func resultScrollView(result: CBTIEngine.TitrationResult) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                StatsCard(result: result, nightCount: eligibleNightCount)
                ActionCard(result: result)

                if result.action == .safetyHold {
                    SafetyHoldCard()
                }

                if result.action == .insufficientData {
                    insufficientDataCard
                } else {
                    wakeTimePicker
                    proposedScheduleCard
                    applyButton
                }

                if viewModel.applied {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color.brandAction)
                        Text("Schedule applied successfully.")
                            .font(.roundedSubhead())
                            .foregroundStyle(Color.brandAction)
                    }
                    .padding(12)
                    .background(Color.secondaryContainer)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                if let error = viewModel.applyError {
                    HStack(spacing: 8) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.seError)
                        Text("Could not save the schedule: \(error)")
                            .font(.roundedSubhead())
                            .foregroundStyle(Color.seError)
                    }
                    .padding(12)
                    .background(Color.errorContainer)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
    }

    private var insufficientDataCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.title2)
                .foregroundStyle(Color.seNeutral)
            Text("Need at least 4 valid nights. You have \(eligibleNightCount) so far.")
                .font(.roundedSubhead())
                .foregroundStyle(Color.onSurface.opacity(0.7))
            Spacer()
        }
        .cardStyle()
    }

    private var wakeTimePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Fixed Wake Time")
                .sectionLabelStyle()
            Stepper(
                "Wake at \(viewModel.wakeTimeLabel)",
                value: $viewModel.fixedWakeMinuteOfDay,
                in: 0...1439,
                step: 15
            )
            .font(.roundedBody().monospacedDigit())
            .foregroundStyle(Color.onSurface)
            .tint(Color.brand)
        }
        .cardStyle()
    }

    private var proposedScheduleCard: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                proposedScheduleTimes
                Spacer()
                proposedWindowDuration
            }
            VStack(alignment: .leading, spacing: 8) {
                proposedScheduleTimes
                proposedWindowDuration
            }
        }
        .cardStyle()
    }

    private var proposedScheduleTimes: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Proposed Schedule")
                .sectionLabelStyle()
            HStack(spacing: 8) {
                Label(viewModel.proposedBedtimeLabel, systemImage: "moon.fill")
                    .foregroundStyle(Color.brand)
                Text("→")
                    .foregroundStyle(Color.seNeutral)
                Label(viewModel.wakeTimeLabel, systemImage: "sun.max.fill")
                    .foregroundStyle(Color.seWarning)
            }
            .font(.dataTitle2())
        }
    }

    @ViewBuilder
    private var proposedWindowDuration: some View {
        if let result = viewModel.titrationResult {
            Text("\(result.proposedWindowMinutes / 60)h \(result.proposedWindowMinutes % 60)m")
                .font(.roundedSubhead())
                .foregroundStyle(Color.seNeutral)
        }
    }

    private var applyButton: some View {
        Button("Apply This Schedule") {
            applyRecommendation()
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(!viewModel.canApply)
        .opacity(viewModel.canApply ? 1 : 0.5)
    }

    // MARK: - Actions

    private func applyRecommendation() {
        guard let (plan, review) = viewModel.buildApplyPayload(
            priorWindowMinutes: priorWindow,
            eligibleNightCount: eligibleNightCount
        ) else { return }

        for existing in activePlans {
            existing.statusRawValue = "superseded"
        }
        modelContext.insert(plan)
        modelContext.insert(review)
        do {
            try modelContext.save()
            viewModel.markApplied()
        } catch {
            modelContext.rollback()
            viewModel.markApplyFailed(error)
        }
    }

    private func calculateRecommendation() {
        viewModel.calculate(
            entries: nonDeduplicatedRecentEntries,
            currentWindowMinutes: priorWindow,
            fixedWakeMinuteOfDay: fixedWakeMinuteOfDay,
            clinicalProfile: clinicalProfile
        )
    }
}

// MARK: - Stats Card

struct StatsCard: View {
    let result: CBTIEngine.TitrationResult
    let nightCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("This Week's Summary")
                .font(.serifTitle2())
                .foregroundStyle(Color.onSurface)
            ViewThatFits(in: .horizontal) {
                HStack {
                    tstStat; Spacer(); efficiencyStat; Spacer(); nightCountStat
                }
                VStack(alignment: .leading, spacing: 12) {
                    tstStat; efficiencyStat; nightCountStat
                }
            }
        }
        .cardStyle()
    }

    private var tstStat: some View {
        StatBlock(
            label: "Avg Sleep Time",
            value: "\(Int(result.averageTST)) min",
            sub: "≈ \(String(format: "%.1f", result.averageTST / 60)) h"
        )
    }

    private var efficiencyStat: some View {
        StatBlock(
            label: "Sleep Quality",
            value: "\(String(format: "%.1f", result.averageSE))%",
            sub: seGrade(result.averageSE)
        )
    }

    private var nightCountStat: some View {
        StatBlock(
            label: "Valid Nights",
            value: "\(nightCount)",
            sub: nightCount >= 4 ? "sufficient" : "need 4+"
        )
    }

    private func seGrade(_ se: Double) -> LocalizedStringKey {
        if se >= 90 { return "highly efficient" }
        if se >= 85 { return "healthy range" }
        return "building drive"
    }
}

private struct StatBlock: View {
    let label: LocalizedStringKey
    let value: LocalizedStringKey
    let sub: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.roundedCaption())
                .foregroundStyle(Color.seNeutral)
            Text(value)
                .font(.dataTitle2())
                .foregroundStyle(Color.onSurface)
            Text(sub)
                .font(.roundedCaption2())
                .foregroundStyle(Color.seNeutral)
        }
    }
}

// MARK: - Action Card (Recommendation Hero)

struct ActionCard: View {
    let result: CBTIEngine.TitrationResult

    private var label: LocalizedStringKey {
        switch result.action {
        case .expand:           return "Expanding Sleep Opportunity"
        case .compress:         return "Consolidating Sleep Window"
        case .hold:             return "Maintaining Sleep Schedule"
        case .safetyHold:       return "Safety Stability Hold"
        case .insufficientData: return "Insufficient data"
        }
    }

    private var icon: String {
        switch result.action {
        case .expand:           return "arrow.up.circle.fill"
        case .compress:         return "arrow.down.circle.fill"
        case .hold:             return "equal.circle.fill"
        case .safetyHold:       return "exclamationmark.triangle.fill"
        case .insufficientData: return "questionmark.circle.fill"
        }
    }

    private var accentColor: Color {
        switch result.action {
        case .expand:           return Color.brandAction
        case .hold:             return Color.brand
        case .compress:         return Color.seWarning
        case .safetyHold:       return Color.seWarning
        case .insufficientData: return Color.seNeutral
        }
    }

    private var containerColor: Color {
        switch result.action {
        case .expand:           return Color.secondaryContainer
        case .hold:             return Color.primaryContainer
        case .compress:         return Color.warningContainer
        case .safetyHold:       return Color.warningContainer
        case .insufficientData: return Color.primaryContainer
        }
    }

    private var reasonText: String {
        let seStr = String(format: "%.1f", result.averageSE)
        switch result.reasonCode {
        case "se_lt_85":
            let format = String(
                localized: "weekly_review.reason.se_lt_85",
                defaultValue: "Your average sleep efficiency was %@%%. We are focusing your sleep window by 15 minutes to strengthen your sleep drive and reduce time awake in bed."
            )
            return String(format: format, seStr)
        case "se_between_85_90":
            let format = String(
                localized: "weekly_review.reason.se_between_85_90",
                defaultValue: "Your sleep efficiency was %@%%. Keep this schedule consistent to lock in your sleep drive."
            )
            return String(format: format, seStr)
        case "se_ge_90":
            let format = String(
                localized: "weekly_review.reason.se_ge_90",
                defaultValue: "Excellent work. Your sleep efficiency was %@%%. We are adding 15 minutes of sleep opportunity this week."
            )
            return String(format: format, seStr)
        case "safety_contraindication_or_sleepiness":
            return String(
                localized: "weekly_review.reason.safety_hold",
                defaultValue: "Safety first: We've locked your schedule to keep you alert and safe during the day."
            )
        case "hit_minimum_floor":
            return String(
                localized: "weekly_review.reason.minimum_floor",
                defaultValue: "Your sleep window has reached its safe minimum. Let's focus on consistency this week."
            )
        case "needs_4_nights":
            return String(localized: "Needs 4 nights of data")
        default:
            return result.reasonCode
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recommendation")
                .sectionLabelStyle()
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 44))
                    .foregroundStyle(accentColor)
                VStack(alignment: .leading, spacing: 4) {
                    Text(label)
                        .font(.serifTitle())
                        .foregroundStyle(accentColor)
                    Text(reasonText)
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.seNeutral)
                }
                Spacer()
            }
        }
        .padding(16)
        .background(containerColor)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(accentColor.opacity(0.25), lineWidth: 1)
        )
    }
}

// MARK: - Safety Hold Card

struct SafetyHoldCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Safety Pause Active", systemImage: "exclamationmark.triangle.fill")
                .font(.roundedLabel())
                .foregroundStyle(Color.seError)
            Text("Your sleep window will not change this week. You reported feeling unsafe due to sleepiness, or a safety flag was detected. Please consult a healthcare provider before continuing to adjust your sleep schedule.")
                .font(.roundedSubhead())
                .foregroundStyle(Color.onSurface.opacity(0.75))
        }
        .padding(16)
        .background(Color.errorContainer)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.seError.opacity(0.3), lineWidth: 1)
        )
    }
}

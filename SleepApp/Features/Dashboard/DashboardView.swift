import SwiftUI
import SwiftData
import UIKit

struct DashboardView: View {

    @Query(sort: \DiaryEntry.bedEntryAt, order: .reverse)
    private var allEntries: [DiaryEntry]

    @Query(
        filter: #Predicate<CompressionPlan> { $0.statusRawValue == "active" },
        sort: \CompressionPlan.effectiveFrom,
        order: .reverse
    )
    private var activePlans: [CompressionPlan]

    @Query private var profiles: [ClinicalProfile]

    @StateObject private var viewModel = DashboardViewModel()
    @StateObject private var lessonStore = LessonProgressStore()
    @State private var showSleepSchool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        if isTrackingOnly {
                            noScheduleCard
                        } else if let plan = activePlans.first {
                            SleepWindowCard(plan: plan)
                        } else {
                            noScheduleCard
                        }

                        if let se = viewModel.averageSleepEfficiencyPercent {
                            EfficiencyCard(efficiency: se, nightCount: viewModel.eligibleNightCount)
                        }

                        if viewModel.hasSafetyFlag {
                            SafetyBannerView()
                        }

                        SleepChartView(entries: viewModel.recentEntries)
                            .cardStyle()

                        SleepSchoolCard(store: lessonStore)
                            .onTapGesture { showSleepSchool = true }

                        if !viewModel.recentEntries.isEmpty {
                            Text(LocalizedStringKey("\(viewModel.eligibleNightCount) of \(viewModel.recentEntries.count) entries this week are valid"))
                                .font(.roundedCaption())
                                .foregroundStyle(Color.seNeutral)
                            
                            AIAnalystCard(
                                entries: viewModel.recentEntries,
                                profile: profiles.first,
                                activePlan: isTrackingOnly ? nil : activePlans.first
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Sleep Dashboard")
            .sheet(isPresented: $showSleepSchool) {
                SleepSchoolView(store: lessonStore)
            }
            .onChange(of: allEntries) { _, newEntries in
                viewModel.update(entries: newEntries)
            }
            .onAppear {
                viewModel.update(entries: allEntries)
            }
        }
    }

    private var isTrackingOnly: Bool {
        guard let profile = profiles.first else { return false }
        return profile.isHighOSARisk || profile.contraindicationsFlagged
    }

    private var noScheduleCard: some View {
        HStack(spacing: 14) {
            Image(systemName: isTrackingOnly ? "book.fill" : "moon.zzz")
                .font(.title2)
                .foregroundStyle(isTrackingOnly ? Color.seWarning : Color.brand)
            VStack(alignment: .leading, spacing: 3) {
                Text(LocalizedStringKey(isTrackingOnly ? "Sleep Diary Mode Active" : "No active sleep schedule"))
                    .font(.roundedLabel())
                    .foregroundStyle(Color.onSurface)
                Text(LocalizedStringKey(isTrackingOnly
                    ? "Consult a healthcare provider before modifying your sleep window."
                    : "Complete your first Weekly Review to set a schedule."))
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }
            Spacer()
        }
        .cardStyle()
    }
}

// MARK: - Sleep School Card

struct SleepSchoolCard: View {
    @ObservedObject var store: LessonProgressStore

    private var nextLesson: CBTILesson? {
        CBTILesson.curriculum.first { !store.completedIDs.contains($0.id) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "books.vertical.fill")
                    .foregroundStyle(Color.brand)
                Text("Sleep School")
                    .font(.roundedLabel())
                    .foregroundStyle(Color.onSurface)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.seNeutral)
            }
            if let next = nextLesson {
                HStack(spacing: 4) {
                    Text("Up next:")
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.seNeutral)
                    Text(LocalizedStringKey(next.title))
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.brand)
                }
            } else {
                Text("All lessons completed!")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.brandAction)
            }
            ProgressView(value: Double(store.completedCount), total: 5)
                .tint(Color.brand)
            Text("\(store.completedCount) of 5 lessons")
                .font(.roundedCaption2())
                .foregroundStyle(Color.seNeutral)
        }
        .cardStyle()
    }
}

// MARK: - Sleep Window Card

struct SleepWindowCard: View {
    let plan: CompressionPlan

    private var wakeHH: String  { format(minute: plan.fixedWakeMinuteOfDay) }
    private var bedHH: String {
        var m = plan.fixedWakeMinuteOfDay - plan.windowMinutes
        if m < 0 { m += 1440 }
        return format(minute: m)
    }
    private var windowLabel: String {
        "\(plan.windowMinutes / 60)h \(plan.windowMinutes % 60)m"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current Sleep Schedule")
                .sectionLabelStyle()
            HStack(alignment: .center) {
                TimeBlock(label: "Bedtime", time: bedHH)
                Spacer()
                Image(systemName: "arrow.right")
                    .foregroundStyle(Color.seNeutral)
                Spacer()
                TimeBlock(label: "Wake", time: wakeHH, trailingAlign: true)
            }
            HStack {
                Image(systemName: "clock")
                    .font(.caption)
                    .foregroundStyle(Color.seNeutral)
                Text("Window: \(windowLabel)")
                    .font(.roundedCaption())
                    .foregroundStyle(Color.seNeutral)
            }
        }
        .cardStyle()
    }

    private func format(minute: Int) -> String {
        String(format: "%02d:%02d", minute / 60, minute % 60)
    }
}

private struct TimeBlock: View {
    let label: LocalizedStringKey
    let time: String
    var trailingAlign = false

    var body: some View {
        VStack(alignment: trailingAlign ? .trailing : .leading, spacing: 3) {
            Text(label)
                .font(.roundedCaption2())
                .foregroundStyle(Color.seNeutral)
            Text(time)
                .font(.dataTitle())
                .foregroundStyle(Color.onSurface)
        }
    }
}

// MARK: - Efficiency Card

struct EfficiencyCard: View {
    let efficiency: Double
    let nightCount: Int

    private var statusColor: Color {
        if efficiency >= 90 { return Color.brandAction }
        if efficiency >= 85 { return Color.seWarning }
        return Color.seError
    }

    private var trend: String {
        if efficiency >= 90 { return "↑ Expand" }
        if efficiency >= 85 { return "→ Hold" }
        return "↓ Compress"
    }

    var body: some View {
        let trendKey = LocalizedStringKey(trend)
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text("7-Day Avg Sleep Quality")
                    .sectionLabelStyle()
                Text(String(format: "%.1f%%", efficiency))
                    .font(.dataDisplay())
                    .foregroundStyle(statusColor)
                Text("Based on \(nightCount) valid night\(nightCount == 1 ? "" : "s")")
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
            }
            Spacer()
            VStack(spacing: 4) {
                Circle()
                    .stroke(statusColor.opacity(0.25), lineWidth: 6)
                    .frame(width: 60, height: 60)
                    .overlay {
                        Text(String(trend.prefix(1)))
                            .font(.serifTitle2().bold())
                            .foregroundStyle(statusColor)
                    }
                Text(trendKey)
                    .font(.roundedCaption2())
                    .foregroundStyle(statusColor)
            }
        }
        .cardStyle()
    }
}

// MARK: - AI Analyst Card

struct AIAnalystCard: View {
    let entries: [DiaryEntry]
    let profile: ClinicalProfile?
    let activePlan: CompressionPlan?
    
    @State private var copied = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.roundedLabel())
                    .foregroundStyle(Color.brand)
                Text("AI Sleep Analyst")
                    .font(.roundedLabel())
                    .foregroundStyle(Color.onSurface)
                Spacer()
            }
            
            Text("Generate a privacy-safe, structured prompt containing your sleep logs and schedule parameters. You can copy and paste this into any external AI (like ChatGPT, Claude, or Gemini) for a summary of your sleep patterns.")
                .font(.roundedFootnote())
                .foregroundStyle(Color.seNeutral)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            Button {
                copyPromptToClipboard()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    Text(copied ? "Prompt Copied" : "Copy AI Prompt")
                }
                .frame(maxWidth: .infinity)
                .font(.roundedLabel())
            }
            .buttonStyle(PrimaryButtonStyle())
        }
        .cardStyle()
    }
    
    private func copyPromptToClipboard() {
        let generator = AIPromptGenerator(entries: entries, profile: profile, activePlan: activePlan)
        let prompt = generator.generatePrompt()
        
        UIPasteboard.general.string = prompt
        
        withAnimation {
            copied = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                copied = false
            }
        }
    }
}

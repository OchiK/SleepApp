import SwiftUI

struct ScreeningView: View {
    let storage: StorageService
    let onComplete: () -> Void

    // Wizard step (0: Welcome, 1: Breathing Risks, 2: Health Warnings)
    @State private var currentStep = 0

    // STOP items — nil means unanswered
    @State private var snoring: Bool? = nil
    @State private var tired: Bool? = nil
    @State private var observedApnea: Bool? = nil
    @State private var highBP: Bool? = nil
    // BANG items
    @State private var bmiOver35: Bool? = nil
    @State private var ageOver50: Bool? = nil
    @State private var neckOver40: Bool? = nil
    @State private var sexMale: Bool? = nil
    // Contraindications
    @State private var bipolarRisk: Bool? = nil
    @State private var seizureDisorder: Bool? = nil
    @State private var fallRisk: Bool? = nil
    @State private var cardiopulmonary: Bool? = nil

    @State private var saveError: String?

    // MARK: - Computed

    private var stopBangScore: Int {
        [snoring, tired, observedApnea, highBP, bmiOver35, ageOver50, neckOver40, sexMale]
            .filter { $0 == true }.count
    }

    private var isHighOSARisk: Bool {
        let score = stopBangScore
        if score >= 5 { return true }
        if score >= 3 && ((sexMale ?? false) || (bmiOver35 ?? false) || (neckOver40 ?? false)) { return true }
        return false
    }

    private var hasContraindication: Bool {
        (bipolarRisk ?? false) || (seizureDisorder ?? false) || (fallRisk ?? false) || (cardiopulmonary ?? false)
    }

    private var isStep1Complete: Bool {
        [snoring, tired, observedApnea, highBP, bmiOver35, ageOver50, neckOver40, sexMale].allSatisfy { $0 != nil }
    }

    private var isStep2Complete: Bool {
        [bipolarRisk, seizureDisorder, fallRisk, cardiopulmonary].allSatisfy { $0 != nil }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        switch currentStep {
                        case 0: welcomeStep
                        case 1: breathingRisksStep
                        default: healthWarningsStep
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle(stepTitle)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if currentStep > 0 {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) { currentStep -= 1 }
                        } label: {
                            Label("Back", systemImage: "chevron.left")
                        }
                    }
                }
            }
        }
    }

    private var stepTitle: LocalizedStringKey {
        switch currentStep {
        case 0: return "About You"
        case 1: return "Breathing Risks"
        default: return "Health Warnings"
        }
    }

    // MARK: - Step Views

    private var welcomeStep: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Color.brand)
                Text("Let's customize your therapy.")
                    .font(.serifTitle())
                    .foregroundStyle(Color.onSurface)
                Text("A few brief clinical questions help set safe, effective therapy parameters. Your answers are stored only on this device and stay completely private.")
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                screeningPreviewRow(icon: "waveform.path", title: "Breathing Risks", description: "8 questions about sleep apnea indicators")
                Divider()
                screeningPreviewRow(icon: "cross.case.fill", title: "Health Warnings", description: "4 questions about conditions requiring supervision")
            }
            .cardStyle()

            Button("Continue to Screening") {
                withAnimation(.easeInOut(duration: 0.25)) { currentStep = 1 }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private func screeningPreviewRow(
        icon: String,
        title: LocalizedStringKey,
        description: LocalizedStringKey
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.brand)
                .frame(width: 22, alignment: .center)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.roundedLabel())
                    .foregroundStyle(Color.onSurface)
                Text(description)
                    .font(.roundedCaption())
                    .foregroundStyle(Color.seNeutral)
            }
        }
    }

    private var breathingRisksStep: some View {
        VStack(spacing: 16) {
            stopBangCard
            riskScoreCard
            Button("Next: Health Warnings") {
                withAnimation(.easeInOut(duration: 0.25)) { currentStep = 2 }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!isStep1Complete)
            .opacity(isStep1Complete ? 1 : 0.45)
        }
    }

    private var healthWarningsStep: some View {
        VStack(spacing: 16) {
            contraindicationsCard
            if isHighOSARisk || hasContraindication {
                PhysicianAlertCard()
            }
            if let error = saveError {
                errorCard(error)
            }
            Button("Finish Setup") {
                saveAndComplete()
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!isStep2Complete)
            .opacity(isStep2Complete ? 1 : 0.45)
        }
    }

    // MARK: - Cards

    private var stopBangCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sleep Apnea Risk — STOP-BANG")
                    .sectionLabelStyle()
                Text("8 validated indicators for obstructive sleep apnea risk.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }

            DiagnosticCard(question: "Do you snore loudly?", clinicalNote: "Snoring from airway collapse is the most common OSA symptom.", icon: "waveform.path", isOn: $snoring)
            DiagnosticCard(question: "Do you often feel tired or sleepy during the day?", clinicalNote: "Fragmented sleep from breathing interruptions causes excessive daytime sleepiness.", icon: "zzz", isOn: $tired)
            DiagnosticCard(question: "Has anyone observed you stop breathing during sleep?", clinicalNote: "Witnessed apneas are the most specific clinical predictor of OSA.", icon: "eye.slash", isOn: $observedApnea)
            DiagnosticCard(question: "Do you have or are treated for high blood pressure?", clinicalNote: "Recurrent arousal from apneas activates the stress response, raising blood pressure.", icon: "heart.fill", isOn: $highBP)
            DiagnosticCard(question: "BMI greater than 35?", clinicalNote: "Excess soft tissue around the airway significantly raises collapse risk during sleep.", icon: "figure.stand", isOn: $bmiOver35)
            DiagnosticCard(question: "Age greater than 50?", clinicalNote: "Airway muscle tone decreases with age, increasing the likelihood of obstruction.", icon: "calendar", isOn: $ageOver50)
            DiagnosticCard(question: "Neck circumference greater than 40 cm?", clinicalNote: "A larger neck correlates with more pharyngeal soft tissue and OSA risk.", icon: "ruler", isOn: $neckOver40)
            DiagnosticCard(question: "Sex assigned male at birth?", clinicalNote: "Testosterone promotes upper-airway fat deposition and muscle relaxation during sleep.", icon: "person.fill", isOn: $sexMale)
        }
        .cardStyle()
    }

    private var riskScoreCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Breathing Risk Score")
                    .sectionLabelStyle()
                Spacer()
                HStack(spacing: 4) {
                    Text(stopBangRiskLabel)
                    Text("· \(stopBangScore) / 8")
                }
                .font(.dataTitle2())
                .foregroundStyle(stopBangScoreColor)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.primaryContainer)
                        .frame(height: 12)
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(stopBangScoreColor)
                        .frame(width: geo.size.width * CGFloat(stopBangScore) / 8.0, height: 12)
                        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: stopBangScore)
                }
            }
            .frame(height: 12)

            HStack {
                Text("0").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                Spacer()
                Text("STOP-BANG score").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
                Spacer()
                Text("8").font(.roundedCaption2()).foregroundStyle(Color.seNeutral)
            }

            if isHighOSARisk {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.seError)
                    Text("High apnea risk detected. Your minimum sleep time will be set to 6 hours.")
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.seError)
                }
                .padding(12)
                .background(Color.errorContainer)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .cardStyle()
    }

    private var stopBangScoreColor: Color {
        if isHighOSARisk { return Color.seError }
        if stopBangScore >= 3 { return Color.seWarning }
        return Color.brandAction
    }

    private var stopBangRiskLabel: LocalizedStringKey {
        if isHighOSARisk { return "High" }
        if stopBangScore >= 3 { return "Intermediate" }
        return "Low"
    }

    private var contraindicationsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Health Warnings")
                    .sectionLabelStyle()
                Text("These conditions require medical supervision during sleep restriction.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }

            DiagnosticCard(question: "Bipolar disorder or history of mania", clinicalNote: "Sleep restriction can trigger manic episodes — physician supervision is required before starting.", icon: "bolt.fill", isOn: $bipolarRisk)
            DiagnosticCard(question: "Epilepsy or frequent seizures", clinicalNote: "Sleep deprivation lowers seizure threshold — CBT-I must be medically supervised.", icon: "waveform.path.ecg", isOn: $seizureDisorder)
            DiagnosticCard(question: "High fall risk", clinicalNote: "Initial drowsiness from sleep restriction increases accident and fall risk.", icon: "figure.fall", isOn: $fallRisk)
            DiagnosticCard(question: "Unstable heart or lung condition", clinicalNote: "Severe sleep restriction may stress the cardiovascular and respiratory systems.", icon: "lungs.fill", isOn: $cardiopulmonary)
        }
        .cardStyle()
    }

    private func errorCard(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(Color.seError)
            Text("Could not save your screening: \(message)")
                .font(.roundedFootnote())
                .foregroundStyle(Color.seError)
        }
        .padding(12)
        .background(Color.errorContainer)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Actions

    private func saveAndComplete() {
        let profile = ClinicalProfile(
            stopSnoring: snoring ?? false,
            stopTired: tired ?? false,
            stopObservedApnea: observedApnea ?? false,
            stopHighBloodPressure: highBP ?? false,
            bangBMIOver35: bmiOver35 ?? false,
            bangAgeOver50: ageOver50 ?? false,
            bangNeckOver40Cm: neckOver40 ?? false,
            bangSexAssignedMale: sexMale ?? false,
            hasBipolarOrManiaRisk: bipolarRisk ?? false,
            hasSeizureDisorder: seizureDisorder ?? false,
            hasFallRisk: fallRisk ?? false,
            hasUnstableCardiopulmonaryCondition: cardiopulmonary ?? false,
            completedAt: Date()
        )
        let minimumWindowMinutes = profile.isHighOSARisk ? 360 : 300
        let initialPlan = CompressionPlan(
            fixedWakeMinuteOfDay: 360,
            windowMinutes: max(420, minimumWindowMinutes),
            statusRawValue: "active"
        )
        do {
            try storage.completeOnboarding(profile: profile, initialPlan: initialPlan)
            saveError = nil
            onComplete()
        } catch {
            saveError = error.localizedDescription
        }
    }
}

// MARK: - Yes/No Picker

private struct YesNoPicker: View {
    @Binding var selection: Bool?

    var body: some View {
        HStack(spacing: 0) {
            pickerButton(label: "Yes", value: true)
            Divider().frame(height: 30)
            pickerButton(label: "No", value: false)
        }
        .fixedSize()
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color.brand.opacity(0.35), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func pickerButton(label: LocalizedStringKey, value: Bool) -> some View {
        let isSelected = selection == value
        Button {
            withAnimation(.easeInOut(duration: 0.15)) { selection = value }
        } label: {
            Text(label)
                .font(.roundedLabel())
                .foregroundStyle(isSelected ? Color.white : Color.onSurface.opacity(0.5))
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(isSelected ? Color.brand : Color.clear)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Diagnostic Card

private struct DiagnosticCard: View {
    let question: LocalizedStringKey
    let clinicalNote: LocalizedStringKey
    let icon: String
    @Binding var isOn: Bool?

    @State private var showNote = false

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 12) {
                questionContent
                    .frame(minWidth: 160, maxWidth: .infinity, alignment: .leading)
                YesNoPicker(selection: $isOn)
            }

            VStack(alignment: .leading, spacing: 12) {
                questionContent
                YesNoPicker(selection: $isOn)
            }
        }
        .padding(12)
        .background(Color.appBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var questionContent: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.brand)
                .frame(width: 22, alignment: .center)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(question)
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { showNote.toggle() }
                } label: {
                    Label("Why does this matter?", systemImage: showNote ? "info.circle.fill" : "info.circle")
                        .font(.roundedCaption())
                        .foregroundStyle(Color.brand.opacity(0.75))
                }
                .buttonStyle(.plain)

                if showNote {
                    Text(clinicalNote)
                        .font(.roundedCaption())
                        .foregroundStyle(Color.seNeutral)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }
}

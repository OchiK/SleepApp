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

    @State private var disclaimerAccepted = false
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
        case 0: return "Safety Self-Check"
        case 1: return "Breathing Habits"
        default: return "Additional Safety Flags"
        }
    }

    // MARK: - Step Views

    private var welcomeStep: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Color.brand)
                Text("Let's set up your personal sleep routine.")
                    .font(.serifTitle())
                    .foregroundStyle(Color.onSurface)
                Text("A short self-check helps determine whether automated schedule conditioning fits your situation. Your answers stay private on this device.")
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                screeningPreviewRow(icon: "waveform.path", title: "Breathing Habits", description: "8 questions about breathing during sleep")
                Divider()
                screeningPreviewRow(icon: "cross.case.fill", title: "Safety Flags", description: "4 questions about conditions requiring extra care")
            }
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                Text("Important Notice")
                    .sectionLabelStyle()
                Text("This app is for personal self-help and general wellness. It is not a medical device and does not diagnose conditions, provide medical advice, or replace care from a qualified healthcare provider. If you have health concerns, consult a doctor before changing your sleep habits.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.onSurface.opacity(0.75))
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        disclaimerAccepted.toggle()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: disclaimerAccepted ? "checkmark.square.fill" : "square")
                            .font(.title3)
                            .foregroundStyle(disclaimerAccepted ? Color.brandAction : Color.seNeutral)
                        Text("I understand this is a personal self-help tool, not medical advice.")
                            .font(.roundedFootnote())
                            .foregroundStyle(Color.onSurface)
                            .multilineTextAlignment(.leading)
                    }
                }
                .buttonStyle(.plain)
            }
            .cardStyle()

            Button("Continue to Self-Check") {
                withAnimation(.easeInOut(duration: 0.25)) { currentStep = 1 }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!disclaimerAccepted)
            .opacity(disclaimerAccepted ? 1 : 0.45)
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
            Button("Next: Safety Flags") {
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
                ProfessionalReviewCard()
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
                Text("Breathing Self-Check")
                    .sectionLabelStyle()
                Text("8 questions about your breathing habits during sleep.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }

            DiagnosticCard(question: "Do you snore loudly?", clinicalNote: "Loud snoring can be a sign that breathing is interrupted during sleep, which may affect sleep quality.", icon: "waveform.path", isOn: $snoring)
            DiagnosticCard(question: "Do you often feel tired or sleepy during the day?", clinicalNote: "Feeling unrested after a full night's sleep may suggest that sleep quality — not just quantity — needs attention.", icon: "zzz", isOn: $tired)
            DiagnosticCard(question: "Has anyone observed you stop breathing during sleep?", clinicalNote: "Pauses in breathing during sleep can interfere with restorative rest and are worth discussing with a healthcare provider.", icon: "eye.slash", isOn: $observedApnea)
            DiagnosticCard(question: "Do you have or are treated for high blood pressure?", clinicalNote: "High blood pressure and poor sleep quality can be related. A doctor can advise on whether sleep changes are appropriate.", icon: "heart.fill", isOn: $highBP)
            DiagnosticCard(question: "BMI greater than 35?", clinicalNote: "Body weight can affect breathing comfort during sleep. This helps us determine the safest starting schedule for you.", icon: "figure.stand", isOn: $bmiOver35)
            DiagnosticCard(question: "Age greater than 50?", clinicalNote: "Sleep patterns naturally change with age. This helps us tailor the program to your needs.", icon: "calendar", isOn: $ageOver50)
            DiagnosticCard(question: "Neck circumference greater than 40 cm?", clinicalNote: "Neck size is one of several factors used to assess breathing comfort during sleep.", icon: "ruler", isOn: $neckOver40)
            DiagnosticCard(question: "Sex assigned male at birth?", clinicalNote: "Biological factors can influence sleep and breathing patterns. This helps personalize your program.", icon: "person.fill", isOn: $sexMale)
        }
        .cardStyle()
    }

    private var contraindicationsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Additional Safety Flags")
                    .sectionLabelStyle()
                Text("These conditions mean that changing your sleep schedule should only happen with guidance from a healthcare provider.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }

            DiagnosticCard(question: "Bipolar disorder or history of mania", clinicalNote: "Changes to sleep timing can affect mood stability. A healthcare provider should be involved before adjusting your sleep schedule.", icon: "bolt.fill", isOn: $bipolarRisk)
            DiagnosticCard(question: "Epilepsy or frequent seizures", clinicalNote: "Sleep changes may affect seizure threshold. Please consult a healthcare provider before modifying your sleep schedule.", icon: "waveform.path.ecg", isOn: $seizureDisorder)
            DiagnosticCard(question: "High fall risk", clinicalNote: "Increased drowsiness during schedule adjustment may raise fall risk. Extra caution and professional guidance are recommended.", icon: "figure.fall", isOn: $fallRisk)
            DiagnosticCard(question: "Unstable heart or lung condition", clinicalNote: "Adjusting sleep schedules may affect cardiovascular or respiratory comfort. Consult a healthcare provider first.", icon: "lungs.fill", isOn: $cardiopulmonary)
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
        // Flagged users enter Sleep Diary & Self-Help mode; no active schedule is seeded.
        let isFlagged = profile.isHighOSARisk || profile.contraindicationsFlagged
        let initialPlan: CompressionPlan? = isFlagged ? nil : CompressionPlan(
            fixedWakeMinuteOfDay: 360,
            windowMinutes: 420,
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

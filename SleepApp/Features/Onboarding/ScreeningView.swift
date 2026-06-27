import SwiftUI

struct ScreeningView: View {
    let storage: StorageService
    let onComplete: () -> Void

    // STOP items
    @State private var snoring = false
    @State private var tired = false
    @State private var observedApnea = false
    @State private var highBP = false
    // BANG items
    @State private var bmiOver35 = false
    @State private var ageOver50 = false
    @State private var neckOver40 = false
    @State private var sexMale = false
    // Contraindications
    @State private var bipolarRisk = false
    @State private var seizureDisorder = false
    @State private var fallRisk = false
    @State private var cardiopulmonary = false

    @State private var showPhysicianAlert = false
    @State private var saveError: String?

    private var stopBangScore: Int {
        [snoring, tired, observedApnea, highBP, bmiOver35, ageOver50, neckOver40, sexMale]
            .filter { $0 }.count
    }

    private var isHighOSARisk: Bool {
        let score = stopBangScore
        if score >= 5 { return true }
        if score >= 3 && (sexMale || bmiOver35 || neckOver40) { return true }
        return false
    }

    private var hasContraindication: Bool {
        bipolarRisk || seizureDisorder || fallRisk || cardiopulmonary
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        heroHeader
                        stopBangCard
                        riskScoreCard
                        contraindicationsCard
                        if isHighOSARisk || hasContraindication {
                            PhysicianAlertCard()
                        }
                        if let saveError {
                            errorCard(saveError)
                        }
                        completeButton
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Initial Health Check")
            .navigationBarTitleDisplayMode(.large)
            .alert("Physician Consultation Recommended", isPresented: $showPhysicianAlert) {
                Button("I understand — continue") { saveAndComplete() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Based on your answers, please discuss CBT-I sleep restriction with your physician before proceeding. You may continue, but do so with caution.")
            }
        }
    }

    // MARK: - Cards

    private var heroHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "moon.stars.fill")
                .font(.largeTitle)
                .foregroundStyle(Color.brand)
            Text("Let's make sure CBT-I is right for you.")
                .font(.serifTitle())
                .foregroundStyle(Color.onSurface)
            Text("Answer these brief clinical questions honestly. Your responses are stored only on this device and guide the therapy parameters.")
                .font(.roundedBody())
                .foregroundStyle(Color.onSurface.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var stopBangCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sleep Apnea Risk — STOP-BANG")
                    .sectionLabelStyle()
                Text("8 validated indicators for obstructive sleep apnea risk.")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }

            DiagnosticCard(
                question: "Do you snore loudly?",
                clinicalNote: "Snoring from airway collapse is the most common OSA symptom.",
                icon: "waveform.path",
                isOn: $snoring
            )
            DiagnosticCard(
                question: "Do you often feel tired or sleepy during the day?",
                clinicalNote: "Fragmented sleep from breathing interruptions causes excessive daytime sleepiness.",
                icon: "zzz",
                isOn: $tired
            )
            DiagnosticCard(
                question: "Has anyone observed you stop breathing during sleep?",
                clinicalNote: "Witnessed apneas are the most specific clinical predictor of OSA.",
                icon: "eye.slash",
                isOn: $observedApnea
            )
            DiagnosticCard(
                question: "Do you have or are treated for high blood pressure?",
                clinicalNote: "Recurrent arousal from apneas activates the stress response, raising blood pressure.",
                icon: "heart.fill",
                isOn: $highBP
            )
            DiagnosticCard(
                question: "BMI greater than 35?",
                clinicalNote: "Excess soft tissue around the airway significantly raises collapse risk during sleep.",
                icon: "figure.stand",
                isOn: $bmiOver35
            )
            DiagnosticCard(
                question: "Age greater than 50?",
                clinicalNote: "Airway muscle tone decreases with age, increasing the likelihood of obstruction.",
                icon: "calendar",
                isOn: $ageOver50
            )
            DiagnosticCard(
                question: "Neck circumference greater than 40 cm?",
                clinicalNote: "A larger neck correlates with more pharyngeal soft tissue and OSA risk.",
                icon: "ruler",
                isOn: $neckOver40
            )
            DiagnosticCard(
                question: "Sex assigned male at birth?",
                clinicalNote: "Testosterone promotes upper-airway fat deposition and muscle relaxation during sleep.",
                icon: "person.fill",
                isOn: $sexMale
            )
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

            // Segmented risk gauge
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
                Text("0")
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
                Spacer()
                Text("STOP-BANG score")
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
                Spacer()
                Text("8")
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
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

            DiagnosticCard(
                question: "Bipolar disorder or history of mania",
                clinicalNote: "Sleep restriction can trigger manic episodes — physician supervision is required before starting.",
                icon: "bolt.fill",
                isOn: $bipolarRisk
            )
            DiagnosticCard(
                question: "Epilepsy or frequent seizures",
                clinicalNote: "Sleep deprivation lowers seizure threshold — CBT-I must be medically supervised.",
                icon: "waveform.path.ecg",
                isOn: $seizureDisorder
            )
            DiagnosticCard(
                question: "High fall risk",
                clinicalNote: "Initial drowsiness from sleep restriction increases accident and fall risk.",
                icon: "figure.fall",
                isOn: $fallRisk
            )
            DiagnosticCard(
                question: "Unstable heart or lung condition",
                clinicalNote: "Severe sleep restriction may stress the cardiovascular and respiratory systems.",
                icon: "lungs.fill",
                isOn: $cardiopulmonary
            )

            if hasContraindication {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.seWarning)
                    Text("One or more health warnings flagged. Please consult your doctor before starting sleep restriction.")
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.seWarning)
                }
                .padding(12)
                .background(Color.warningContainer)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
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

    private var completeButton: some View {
        Button("Complete Screening") {
            if isHighOSARisk || hasContraindication {
                showPhysicianAlert = true
            } else {
                saveAndComplete()
            }
        }
        .buttonStyle(PrimaryButtonStyle())
    }

    // MARK: - Actions

    private func saveAndComplete() {
        let profile = ClinicalProfile(
            stopSnoring: snoring,
            stopTired: tired,
            stopObservedApnea: observedApnea,
            stopHighBloodPressure: highBP,
            bangBMIOver35: bmiOver35,
            bangAgeOver50: ageOver50,
            bangNeckOver40Cm: neckOver40,
            bangSexAssignedMale: sexMale,
            hasBipolarOrManiaRisk: bipolarRisk,
            hasSeizureDisorder: seizureDisorder,
            hasFallRisk: fallRisk,
            hasUnstableCardiopulmonaryCondition: cardiopulmonary,
            completedAt: Date()
        )
        do {
            try storage.saveClinicalProfile(profile)
            saveError = nil
            onComplete()
        } catch {
            saveError = error.localizedDescription
        }
    }
}

// MARK: - Diagnostic Card

private struct DiagnosticCard: View {
    let question: LocalizedStringKey
    let clinicalNote: LocalizedStringKey
    let icon: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.brand)
                .frame(width: 22, alignment: .center)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 3) {
                Text(question)
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
                Text(clinicalNote)
                    .font(.roundedCaption())
                    .foregroundStyle(Color.seNeutral)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Color.brand)
        }
        .padding(12)
        .background(Color.appBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

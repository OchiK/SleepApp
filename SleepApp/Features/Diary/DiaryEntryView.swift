import SwiftUI

struct DiaryEntryView: View {
    let storage: StorageService
    private let existingEntry: DiaryEntry?

    @StateObject private var viewModel: DiaryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showSavedOverlay = false
    @State private var showDeleteConfirmation = false
    @State private var showExtras = false

    init(storage: StorageService, existingEntry: DiaryEntry? = nil) {
        self.storage = storage
        self.existingEntry = existingEntry
        _viewModel = StateObject(wrappedValue: DiaryViewModel(storage: storage, existingEntry: existingEntry))
    }

    var body: some View {
        if existingEntry != nil {
            formContent
                .navigationTitle("Edit Log")
                .navigationBarTitleDisplayMode(.inline)
                .alertModifiers(
                    showDelete: $showDeleteConfirmation,
                    onDeleteConfirm: { deleteEntry() }
                )
                .onChange(of: viewModel.saved) { _, saved in
                    if saved {
                        showSavedOverlay = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            showSavedOverlay = false
                            dismiss()
                        }
                    }
                }
        } else {
            NavigationStack {
                formContent
                    .navigationTitle("Sleep Log")
                    .alertModifiers(
                        showDelete: $showDeleteConfirmation,
                        onDeleteConfirm: {}
                    )
                    .onChange(of: viewModel.saved) { _, saved in
                        if saved {
                            showSavedOverlay = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                showSavedOverlay = false
                                resetForm()
                            }
                        }
                    }
            }
        }
    }

    private var formContent: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    healthKitButton
                    dialCard
                    interruptionsCard
                    ratingsCard
                    extrasSection
                    if let error = viewModel.validationError {
                        errorBanner(error)
                    }
                    saveButton
                    if existingEntry != nil {
                        deleteButton
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            if showSavedOverlay {
                Color.black.opacity(0.25)
                    .ignoresSafeArea()
                    .transition(.opacity)
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color.brand)
                    Text("Logged")
                        .font(.roundedLabel())
                        .foregroundStyle(Color.onSurface)
                }
                .padding(32)
                .background(Color.appBackground)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 16, y: 4)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showSavedOverlay)
    }

    // MARK: - Cards

    private var healthKitButton: some View {
        VStack(spacing: 8) {
            Button {
                Task { await viewModel.autofillFromHealthKit() }
            } label: {
                HStack(spacing: 10) {
                    if viewModel.isFetchingHealthData {
                        ProgressView()
                            .tint(Color.brand)
                    } else {
                        Image(systemName: "heart.text.square")
                    }
                    Text("Auto-fill from Apple Health")
                        .font(.roundedLabel())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .tint(Color.brand)
            .disabled(viewModel.isFetchingHealthData)

            if let error = viewModel.healthKitError {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundStyle(Color.seError)
                    Text(LocalizedStringKey(error))
                        .font(.roundedFootnote())
                        .foregroundStyle(Color.seError)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.errorContainer)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private var dialCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sleep Window")
                    .sectionLabelStyle()
                Text("Drag the handles to set your lights-out and rise times")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }

            SleepDialView(
                lightsOutAt: dialLightsOutBinding,
                outOfBedAt: dialOutOfBedBinding,
                sleepOnsetLatencyMinutes: viewModel.sleepOnsetLatencyMinutes,
                wakeAfterSleepOnsetMinutes: viewModel.wakeAfterSleepOnsetMinutes
            )

            Divider()

            VStack(alignment: .leading, spacing: 2) {
                Text("Supplementary Times")
                    .sectionLabelStyle()
                Text("Dates can span midnight.")
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
            }
            JournalDatePicker("Got into bed",    selection: $viewModel.bedEntryAt)
            JournalDatePicker("Final awakening", selection: $viewModel.finalAwakeningAt)
        }
        .cardStyle()
    }

    /// The 24-hour dial represents one sleep window. Keep the related diary
    /// endpoints together and normalize the selected clock time to that window.
    private var dialLightsOutBinding: Binding<Date> {
        Binding(
            get: { viewModel.lightsOutAt },
            set: { selectedTime in
                let calendar = Calendar.current
                let oldLightsOut = viewModel.lightsOutAt
                let wakeDay = calendar.startOfDay(for: viewModel.outOfBedAt)
                var components = calendar.dateComponents([.hour, .minute], from: selectedTime)
                components.year = calendar.component(.year, from: wakeDay)
                components.month = calendar.component(.month, from: wakeDay)
                components.day = calendar.component(.day, from: wakeDay)

                guard var normalized = calendar.date(from: components) else { return }
                if normalized >= viewModel.outOfBedAt {
                    normalized = calendar.date(byAdding: .day, value: -1, to: normalized) ?? normalized
                }

                let delta = normalized.timeIntervalSince(oldLightsOut)
                viewModel.lightsOutAt = normalized
                viewModel.bedEntryAt = viewModel.bedEntryAt.addingTimeInterval(delta)
            }
        )
    }

    private var dialOutOfBedBinding: Binding<Date> {
        Binding(
            get: { viewModel.outOfBedAt },
            set: { selectedTime in
                let calendar = Calendar.current
                let oldOutOfBed = viewModel.outOfBedAt
                let lightsOutDay = calendar.startOfDay(for: viewModel.lightsOutAt)
                var components = calendar.dateComponents([.hour, .minute], from: selectedTime)
                components.year = calendar.component(.year, from: lightsOutDay)
                components.month = calendar.component(.month, from: lightsOutDay)
                components.day = calendar.component(.day, from: lightsOutDay)

                guard var normalized = calendar.date(from: components) else { return }
                if normalized <= viewModel.lightsOutAt {
                    normalized = calendar.date(byAdding: .day, value: 1, to: normalized) ?? normalized
                }

                let delta = normalized.timeIntervalSince(oldOutOfBed)
                viewModel.outOfBedAt = normalized
                viewModel.finalAwakeningAt = viewModel.finalAwakeningAt.addingTimeInterval(delta)
            }
        )
    }

    private var interruptionsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Sleep Interruptions")
                .sectionLabelStyle()
            Divider()
            MinuteSlider(
                label: "Time to fall asleep",
                value: $viewModel.sleepOnsetLatencyMinutes,
                range: 0...180,
                warningThreshold: 30
            )
            MinuteSlider(
                label: "Awake during the night",
                value: $viewModel.wakeAfterSleepOnsetMinutes,
                range: 0...300,
                warningThreshold: 45
            )
            StepperRow(
                label: "Times woken up",
                unit: nil,
                value: $viewModel.awakeningCount,
                range: 0...30, step: 1
            )
        }
        .cardStyle()
    }

    private var ratingsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Ratings")
                    .sectionLabelStyle()
                Text("0 = worst, 10 = best/most")
                    .font(.roundedFootnote())
                    .foregroundStyle(Color.seNeutral)
            }
            Divider()
            RatingSlider(
                label: "Sleep satisfaction",
                value: $viewModel.sleepSatisfaction,
                lowLabel: "Terrible",
                highLabel: "Excellent"
            )
            RatingSlider(
                label: "Yesterday's daytime sleepiness",
                value: $viewModel.daytimeSleepiness,
                lowLabel: "Alert",
                highLabel: "Very sleepy"
            )
        }
        .cardStyle()
    }

    private var safetyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Safety")
                .sectionLabelStyle()
            Toggle(isOn: $viewModel.feltUnsafeDueToSleepiness) {
                Text("I felt unsafe due to sleepiness yesterday")
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
            }
            .tint(Color.brand)
            if viewModel.feltUnsafeDueToSleepiness {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.seWarning)
                    Text("A safety pause will be applied — your sleep time will not be reduced at your next review.")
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

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Notes")
                .sectionLabelStyle()
            TextEditor(text: $viewModel.notes)
                .font(.roundedBody())
                .foregroundStyle(Color.onSurface)
                .frame(minHeight: 88)
                .scrollContentBackground(.hidden)
                .padding(10)
                .background(Color.appBackground)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .cardStyle()
    }

    private var extrasSection: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    showExtras.toggle()
                }
            } label: {
                HStack {
                    Text("Additional Notes & Safety Options")
                        .font(.roundedLabel())
                        .foregroundStyle(Color.onSurface)
                    Spacer()
                    Image(systemName: showExtras ? "chevron.up" : "chevron.down")
                        .font(.roundedCaption())
                        .foregroundStyle(Color.seNeutral)
                }
                .padding(16)
                .background(Color.appBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.primaryContainer, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            if showExtras {
                VStack(spacing: 16) {
                    safetyCard
                    notesCard
                }
                .padding(.top, 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "xmark.circle.fill")
                .foregroundStyle(Color.seError)
            Text(message)
                .font(.roundedFootnote())
                .foregroundStyle(Color.seError)
        }
        .padding(12)
        .background(Color.errorContainer)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var saveButton: some View {
        Button(existingEntry != nil ? LocalizedStringKey("Save Changes") : LocalizedStringKey("Save Entry")) {
            viewModel.save()
        }
        .buttonStyle(PrimaryButtonStyle())
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteConfirmation = true
        } label: {
            Text("Delete Entry")
                .font(.roundedLabel())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .buttonStyle(.bordered)
        .tint(Color.seError)
    }

    private func deleteEntry() {
        guard let entry = existingEntry else { return }
        try? storage.deleteDiaryEntry(entry)
        dismiss()
    }

    // MARK: - Reset

    private func resetForm() {
        let newVM = DiaryViewModel(storage: storage)
        viewModel.bedEntryAt                  = newVM.bedEntryAt
        viewModel.lightsOutAt                 = newVM.lightsOutAt
        viewModel.finalAwakeningAt            = newVM.finalAwakeningAt
        viewModel.outOfBedAt                  = newVM.outOfBedAt
        viewModel.sleepOnsetLatencyMinutes    = newVM.sleepOnsetLatencyMinutes
        viewModel.wakeAfterSleepOnsetMinutes  = newVM.wakeAfterSleepOnsetMinutes
        viewModel.awakeningCount              = newVM.awakeningCount
        viewModel.sleepSatisfaction           = newVM.sleepSatisfaction
        viewModel.daytimeSleepiness           = newVM.daytimeSleepiness
        viewModel.feltUnsafeDueToSleepiness   = false
        viewModel.notes                        = ""
        viewModel.validationError             = nil
        viewModel.saved                        = false
        viewModel.healthKitError              = nil
    }
}

// MARK: - Alert helper

private extension View {
    func alertModifiers(
        showDelete: Binding<Bool>,
        onDeleteConfirm: @escaping () -> Void
    ) -> some View {
        self
            .alert("Delete Entry?", isPresented: showDelete) {
                Button("Delete", role: .destructive) { onDeleteConfirm() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone.")
            }
    }
}

// MARK: - JournalDatePicker

private struct JournalDatePicker: View {
    let label: LocalizedStringKey
    @Binding var selection: Date
    @State private var isEditingTime = false

    init(_ label: LocalizedStringKey, selection: Binding<Date>) {
        self.label = label
        self._selection = selection
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.roundedCaption())
                .foregroundStyle(Color.seNeutral)
            ViewThatFits(in: .horizontal) {
                HStack {
                    datePicker
                    Spacer()
                    timeButton
                }
                VStack(alignment: .leading, spacing: 8) {
                    timeButton
                    datePicker
                }
            }
        }
        .sheet(isPresented: $isEditingTime) {
            NavigationStack {
                DatePicker(
                    "Time",
                    selection: $selection,
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding()
                .navigationTitle(label)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { isEditingTime = false }
                    }
                }
            }
            .presentationDetents([.height(360)])
            .presentationDragIndicator(.visible)
        }
    }

    private var datePicker: some View {
        DatePicker("Date", selection: $selection, displayedComponents: .date)
            .labelsHidden()
            .tint(Color.brand)
    }

    private var timeButton: some View {
        Button {
            isEditingTime = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .font(.body)
                Text(selection.formatted(date: .omitted, time: .shortened))
                    .font(.dataTitle())
            }
            .foregroundStyle(Color.brandMid)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.primaryContainer)
            .clipShape(RoundedRectangle(cornerRadius: DesignRadius.md, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - MinuteSlider

private struct MinuteSlider: View {
    let label: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    var warningThreshold: Int = Int.max

    private var sliderTint: Color {
        value > warningThreshold ? Color.seWarning : Color.brand
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
                Spacer()
                Text("\(value) min")
                    .font(.roundedLabel().monospacedDigit())
                    .foregroundStyle(Color.brandMid)
            }
            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { value = (Int($0) / 5) * 5 }
                ),
                in: Double(range.lowerBound)...Double(range.upperBound),
                step: 5
            )
            .tint(sliderTint)
        }
    }
}

// MARK: - StepperRow

private struct StepperRow: View {
    let label: LocalizedStringKey
    let unit: LocalizedStringKey?
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
                Spacer()
                if let unit = unit {
                    Text("\(value) ") + Text(unit)
                } else {
                    Text("\(value)")
                }
            }
            .font(.roundedLabel().monospacedDigit())
            .foregroundStyle(Color.brandMid)
            
            Stepper("", value: $value, in: range, step: step)
                .labelsHidden()
                .tint(Color.brand)
        }
    }
}

// MARK: - RatingSlider

private struct RatingSlider: View {
    let label: LocalizedStringKey
    @Binding var value: Int
    let lowLabel: LocalizedStringKey
    let highLabel: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
                Spacer()
                Text("\(value) / 10")
                    .font(.roundedLabel().monospacedDigit())
                    .foregroundStyle(Color.brandMid)
            }
            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { value = Int($0.rounded()) }
                ),
                in: 0...10, step: 1
            )
            .tint(Color.brand)
            HStack {
                Text(lowLabel)
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
                Spacer()
                Text(highLabel)
                    .font(.roundedCaption2())
                    .foregroundStyle(Color.seNeutral)
            }
        }
    }
}

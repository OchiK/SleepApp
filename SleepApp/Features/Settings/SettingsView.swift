import SwiftUI

struct SettingsView: View {
    let storage: StorageService
    
    @AppStorage("sleep_reminders_enabled") private var remindersEnabled = true
    @AppStorage("sleep_reminder_hour") private var reminderHour = 8
    @AppStorage("sleep_reminder_minute") private var reminderMinute = 0
    
    @State private var showDeleteConfirmation = false
    @State private var healthKitAuthorized = false
    @State private var reminderTime = Date()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        notificationsCard
                        healthKitCard
                        screeningCard
                        exportCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                syncTimeState()
                checkHealthKitStatus()
            }
            .onChange(of: reminderTime) { _, newTime in
                updateReminderTime(from: newTime)
            }
            .alert("Retake Safety Self-Assessment", isPresented: $showDeleteConfirmation) {
                Button("Retake", role: .destructive) {
                    retakeScreening()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Retaking the self-assessment will reset your sleep schedule parameters. Your sleep logs will be preserved. Continue?")
            }
        }
    }
    
    // MARK: - Cards
    
    private var notificationsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Notifications")
                .sectionLabelStyle()
            Divider()
            
            Toggle("Daily Sleep Reminders", isOn: $remindersEnabled)
                .font(.roundedBody())
                .foregroundStyle(Color.onSurface)
                .tint(Color.brand)
                .onChange(of: remindersEnabled) { _, _ in
                    rescheduleNotifications()
                }
            
            if remindersEnabled {
                DatePicker(
                    "Reminder Time",
                    selection: $reminderTime,
                    displayedComponents: .hourAndMinute
                )
                .font(.roundedBody())
                .foregroundStyle(Color.onSurface)
                .tint(Color.brand)
            }
        }
        .cardStyle()
    }
    
    private var healthKitCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Apple Health Sync")
                .sectionLabelStyle()
            Divider()
            
            HStack {
                Text("Sync Status")
                    .font(.roundedBody())
                    .foregroundStyle(Color.onSurface)
                Spacer()
                HStack(spacing: 6) {
                    Circle()
                        .fill(healthKitAuthorized ? Color.brandAction : Color.seNeutral)
                        .frame(width: 8, height: 8)
                    Text(healthKitAuthorized ? "Connected" : "Not Connected")
                        .font(.roundedSubhead())
                        .foregroundStyle(healthKitAuthorized ? Color.brandAction : Color.seNeutral)
                }
            }
            
            if !healthKitAuthorized {
                Button {
                    requestHealthKitAccess()
                } label: {
                    Text("Connect Health Data")
                        .font(.roundedLabel())
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 4)
            }
        }
        .cardStyle()
    }
    
    private var screeningCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Safety Self-Assessment")
                .sectionLabelStyle()
            Divider()

            Text("Your answers determine whether the app offers schedule conditioning or stays in diary-only mode. This self-check is for personal use and does not provide medical clearance.")
                .font(.roundedFootnote())
                .foregroundStyle(Color.seNeutral)

            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                Text("Retake Safety Self-Assessment")
                    .font(.roundedLabel())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(Color.seError)
        }
        .cardStyle()
    }
    
    // MARK: - Helpers
    
    private func syncTimeState() {
        let cal = Calendar.current
        var comp = DateComponents()
        comp.hour = reminderHour
        comp.minute = reminderMinute
        reminderTime = cal.date(from: comp) ?? Date()
    }
    
    private func updateReminderTime(from date: Date) {
        let cal = Calendar.current
        reminderHour = cal.component(.hour, from: date)
        reminderMinute = cal.component(.minute, from: date)
        rescheduleNotifications()
    }
    
    private func rescheduleNotifications() {
        let loggedToday: Bool
        if let entries = try? storage.fetchWeeklyEntries(for: Date()) {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            formatter.timeZone = TimeZone.current
            let todayKey = formatter.string(from: Date())
            loggedToday = entries.contains { $0.wakeDayKey == todayKey }
        } else {
            loggedToday = false
        }
        NotificationManager.shared.scheduleReminders(hasLoggedToday: loggedToday)
    }
    
    private func checkHealthKitStatus() {
        let manager = HealthKitManager()
        healthKitAuthorized = manager.isHealthDataAvailable
    }
    
    private func requestHealthKitAccess() {
        let manager = HealthKitManager()
        Task {
            do {
                try await manager.requestAuthorization()
                await MainActor.run {
                    healthKitAuthorized = true
                }
            } catch {
                print("HealthKit Authorization failed: \(error)")
            }
        }
    }
    
    private func retakeScreening() {
        do {
            try storage.resetSafetyAssessment()
        } catch {
            print("Failed to reset screening: \(error)")
        }
    }
    
    private var exportCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Export Data")
                .sectionLabelStyle()
            Divider()
            
            Text("Export your sleep logs as a CSV file to share with your healthcare provider or sleep specialist.")
                .font(.roundedFootnote())
                .foregroundStyle(Color.seNeutral)
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
            
            ShareLink(
                item: csvURL,
                preview: SharePreview("SleepLogs.csv", image: Image(systemName: "doc.text"))
            ) {
                Label("Export Sleep Logs (CSV)", systemImage: "square.and.arrow.up")
                    .font(.roundedLabel())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(Color.brand)
        }
        .cardStyle()
    }
    
    private var csvURL: URL {
        let data = storage.exportDiaryCSV()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("SleepLogs.csv")
        try? data.write(to: url)
        return url
    }
}

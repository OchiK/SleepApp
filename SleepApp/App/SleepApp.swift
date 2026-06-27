import SwiftUI
import SwiftData

@main
struct SleepApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var circadianPalette = CircadianPaletteMonitor.shared

    // Initialized once with version-locked schema and no CloudKit.
    private let container: ModelContainer = {
        let schema = Schema(SleepAppSchemaV1.models)
        let config = ModelConfiguration(cloudKitDatabase: .none)
        do {
            return try ModelContainer(
                for: schema,
                migrationPlan: AppSchemaMigrationPlan.self,
                configurations: config
            )
        } catch {
            fatalError("ModelContainer init failed: \(error)")
        }
    }()

    init() {
        configureNavigationBarAppearance()
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .tint(Color.brand)
                .onChange(of: circadianPalette.isEvening) { _, _ in
                    configureNavigationBarAppearance()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    guard newPhase == .active else { return }
                    circadianPalette.refresh()
                    configureNavigationBarAppearance()
                }
        }
        .modelContainer(container)
    }

    private func configureNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.appBackground)
        appearance.shadowColor = .clear

        // Rounded large title
        appearance.largeTitleTextAttributes = [
            .font: UIFont(descriptor: UIFont.systemFont(ofSize: 34, weight: .bold)
                .fontDescriptor.withDesign(.rounded) ?? UIFont.systemFont(ofSize: 34).fontDescriptor,
                          size: 34),
            .foregroundColor: UIColor(Color.onSurface)
        ]
        // Rounded inline title
        appearance.titleTextAttributes = [
            .font: UIFont(descriptor: UIFont.systemFont(ofSize: 17, weight: .semibold)
                .fontDescriptor.withDesign(.rounded) ?? UIFont.systemFont(ofSize: 17).fontDescriptor,
                          size: 17),
            .foregroundColor: UIColor(Color.onSurface)
        ]

        UINavigationBar.appearance().standardAppearance   = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance    = appearance
        UINavigationBar.appearance().tintColor            = UIColor(Color.brand)
    }
}

// MARK: - Root routing view

struct RootView: View {
    let container: ModelContainer

    // Reflects whether the user has completed onboarding.
    @Query private var profiles: [ClinicalProfile]

    // StorageService is created once after the view appears on the main actor.
    @State private var storage: StorageService?

    private var onboardingComplete: Bool {
        profiles.first?.completedAt != nil
    }

    var body: some View {
        Group {
            if let storage {
                if onboardingComplete {
                    MainTabView(storage: storage)
                } else {
                    ScreeningView(storage: storage, onComplete: {})
                        // onComplete closure is empty because onboardingComplete
                        // is driven reactively by the @Query on profiles.
                }
            } else {
                ProgressView("Loading…")
                    .onAppear {
                        // StorageService must be created on the MainActor,
                        // which onAppear guarantees in SwiftUI.
                        storage = StorageService(modelContainer: container)
                    }
            }
        }
    }
}

// MARK: - Main tab shell

struct MainTabView: View {
    let storage: StorageService

    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "moon.stars.fill")
                }

            DiaryEntryView(storage: storage)
                .tabItem {
                    Label("Log Sleep", systemImage: "pencil.and.list.clipboard")
                }

            HistoryView(storage: storage)
                .tabItem {
                    Label("History", systemImage: "clock.fill")
                }

            WeeklyReviewView()
                .tabItem {
                    Label("Weekly Review", systemImage: "calendar.badge.checkmark")
                }

            SettingsView(storage: storage)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(Color.brand)
        .onAppear {
            NotificationManager.shared.requestAuthorization()
        }
    }
}

// MARK: - NotificationManager

import UserNotifications

final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    @Published var isAuthorized: Bool = false
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestAuthorization() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
            }
        }
    }
    
    func scheduleReminders(hasLoggedToday: Bool) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        
        let isEnabled = UserDefaults.standard.object(forKey: "sleep_reminders_enabled") as? Bool ?? true
        guard isEnabled else { return }
        
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else { return }
            
            let content = UNMutableNotificationContent()
            content.title = String(localized: "Good Morning!")
            content.body = String(localized: "Please log your sleep from last night.")
            content.sound = .default
            
            let calendar = Calendar.current
            let now = Date()
            
            let targetHour = UserDefaults.standard.integer(forKey: "sleep_reminder_hour") == 0 ? 8 : UserDefaults.standard.integer(forKey: "sleep_reminder_hour")
            let targetMinute = UserDefaults.standard.integer(forKey: "sleep_reminder_minute")
            
            let currentHour = calendar.component(.hour, from: now)
            let currentMinute = calendar.component(.minute, from: now)
            
            let reminderHasPassedForToday: Bool
            if currentHour > targetHour {
                reminderHasPassedForToday = true
            } else if currentHour == targetHour {
                reminderHasPassedForToday = currentMinute >= targetMinute
            } else {
                reminderHasPassedForToday = false
            }
            
            var daysToSchedule = [Int]()
            if hasLoggedToday {
                daysToSchedule = Array(1...14)
            } else {
                if !reminderHasPassedForToday {
                    daysToSchedule = Array(0...13)
                } else {
                    daysToSchedule = Array(1...14)
                }
            }
            
            for dayOffset in daysToSchedule {
                guard let targetDate = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
                var components = calendar.dateComponents([.year, .month, .day], from: targetDate)
                components.hour = targetHour
                components.minute = targetMinute
                
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(identifier: "sleep_reminder_day_\(dayOffset)", content: content, trigger: trigger)
                
                center.add(request) { error in
                    if let error = error {
                        print("Error scheduling notification: \(error)")
                    }
                }
            }
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}

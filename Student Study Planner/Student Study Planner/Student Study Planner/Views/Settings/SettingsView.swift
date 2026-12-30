import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @AppStorage("dailyStudyGoalMinutes") private var dailyGoalMinutes: Int = 120
    @State private var notificationManager = NotificationManager.shared
    @State private var showingResetAlert = false
    @State private var showingClearAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily Goal") {
                    Stepper("Target: \(dailyGoalMinutes) min / day", value: $dailyGoalMinutes, in: 15...480, step: 15)
                }

                Section("Notifications") {
                    HStack {
                        Text("Study Reminders")
                        Spacer()
                        Text(notificationStatusText)
                            .foregroundStyle(.secondary)
                    }

                    if notificationManager.authorizationStatus == .notDetermined {
                        Button("Enable Notifications") {
                            Task {
                                _ = await notificationManager.requestAuthorization()
                            }
                        }
                    }
                }

                Section("Data Management") {
                    Button("Load Sample Study Data") {
                        showingResetAlert = true
                    }

                    Button("Clear All Data", role: .destructive) {
                        showingClearAlert = true
                    }
                }

                Section("About") {
                    LabeledContent("App", value: "Soundariya Study Planner")
                    LabeledContent("Version", value: "1.0")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                await notificationManager.refreshAuthorizationStatus()
            }
            .alert("Load Sample Data?", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset & Load", role: .destructive) {
                    SampleDataService.resetAndSeed(context: modelContext)
                    dismiss()
                }
            } message: {
                Text("This will replace current courses, tasks, exams, and sessions with sample semester data.")
            }
            .alert("Clear All Data?", isPresented: $showingClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    SampleDataService.clearAll(context: modelContext)
                    dismiss()
                }
            } message: {
                Text("This will permanently remove all courses, tasks, exams, and study sessions.")
            }
        }
    }

    private var notificationStatusText: String {
        switch notificationManager.authorizationStatus {
        case .authorized, .provisional, .ephemeral: "Allowed"
        case .denied: "Denied in Settings"
        case .notDetermined: "Not Requested"
        @unknown default: "Unknown"
        }
    }
}

import SwiftUI

struct ContentView: View {
    enum AppTab: Hashable {
        case today
        case planner
        case focus
        case courses
        case insights
    }

    @State private var selectedTab: AppTab = .today
    @State private var focusTimerManager = FocusTimerManager()

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Today", systemImage: "sun.max.fill", value: AppTab.today) {
                TodayView(
                    onStartFocusForTask: startFocus(for:),
                    onOpenFocusTab: { selectedTab = .focus }
                )
            }

            Tab("Planner", systemImage: "checklist", value: AppTab.planner) {
                PlannerView(onStartFocusForTask: startFocus(for:))
            }

            Tab("Focus", systemImage: "timer", value: AppTab.focus) {
                FocusTimerView(timerManager: focusTimerManager)
            }

            Tab("Courses", systemImage: "books.vertical.fill", value: AppTab.courses) {
                CoursesView()
            }

            Tab("Insights", systemImage: "chart.bar.fill", value: AppTab.insights) {
                InsightsView()
            }
        }
    }

    private func startFocus(for task: StudyTask) {
        focusTimerManager.selectedTask = task
        focusTimerManager.selectedCourse = task.course
        focusTimerManager.selectMode(.pomodoro)
        selectedTab = .focus
    }
}

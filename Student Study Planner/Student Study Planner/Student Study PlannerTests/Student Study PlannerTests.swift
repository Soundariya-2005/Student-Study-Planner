import Foundation
import Testing
import SwiftData
@testable import Soundariya

@Suite("Soundariya Study Planner Tests")
@MainActor
struct SoundariyaTests {
    @Test("Course progress and pending count calculation")
    func courseMetrics() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Course.self, StudyTask.self, Exam.self, StudySession.self,
            configurations: config
        )
        let context = container.mainContext

        let course = Course(name: "Algorithms", code: "CS 301")
        context.insert(course)

        let task1 = StudyTask(title: "Task 1", isCompleted: true, course: course)
        let task2 = StudyTask(title: "Task 2", isCompleted: false, course: course)
        context.insert(task1)
        context.insert(task2)

        let session = StudySession(durationMinutes: 45, course: course, task: task1)
        context.insert(session)

        #expect(course.completedTasksCount == 1)
        #expect(course.pendingTasksCount == 1)
        #expect(course.completionProgress == 0.5)
        #expect(course.totalStudiedMinutes == 45)
    }

    @Test("FocusTimerManager mode switching and duration formatting")
    func focusTimerState() {
        let manager = FocusTimerManager()
        #expect(manager.mode == .pomodoro)
        #expect(manager.formattedRemaining == "25:00")

        manager.selectMode(.deepWork)
        #expect(manager.mode == .deepWork)
        #expect(manager.formattedRemaining == "50:00")

        manager.setDuration(minutes: 10)
        #expect(manager.totalSeconds == 600)
        #expect(manager.formattedRemaining == "10:00")
    }

    @Test("Date relative helpers")
    func dateHelpers() {
        let today = Date()
        #expect(today.relativeDayLabel == "Today")
        #expect(today.countdownBadge == "Today")

        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        #expect(tomorrow.relativeDayLabel == "Tomorrow")
        #expect(tomorrow.countdownBadge == "Tomorrow")
    }
}

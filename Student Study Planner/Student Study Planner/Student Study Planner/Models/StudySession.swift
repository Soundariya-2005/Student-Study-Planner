import Foundation
import SwiftData

enum FocusMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case pomodoro = "Pomodoro"
    case deepWork = "Deep Work"
    case shortBreak = "Short Break"
    case longBreak = "Long Break"

    var id: String { rawValue }

    var defaultMinutes: Int {
        switch self {
        case .pomodoro: 25
        case .deepWork: 50
        case .shortBreak: 5
        case .longBreak: 15
        }
    }

    var isStudySession: Bool {
        self == .pomodoro || self == .deepWork
    }

    var iconName: String {
        switch self {
        case .pomodoro: "timer"
        case .deepWork: "brain.head.profile"
        case .shortBreak: "cup.and.saucer.fill"
        case .longBreak: "figure.walk"
        }
    }
}

@Model
final class StudySession {
    var id: UUID
    var durationMinutes: Int
    var completedAt: Date
    var focusModeRaw: String
    var notes: String

    var course: Course?
    var task: StudyTask?

    init(
        id: UUID = UUID(),
        durationMinutes: Int,
        completedAt: Date = Date(),
        focusMode: FocusMode = .pomodoro,
        notes: String = "",
        course: Course? = nil,
        task: StudyTask? = nil
    ) {
        self.id = id
        self.durationMinutes = durationMinutes
        self.completedAt = completedAt
        self.focusModeRaw = focusMode.rawValue
        self.notes = notes
        self.course = course
        self.task = task
    }

    var focusMode: FocusMode {
        get { FocusMode(rawValue: focusModeRaw) ?? .pomodoro }
        set { focusModeRaw = newValue.rawValue }
    }
}

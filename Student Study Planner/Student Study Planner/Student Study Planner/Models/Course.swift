import Foundation
import SwiftData
import SwiftUI

@Model
final class Course {
    var id: UUID
    var name: String
    var code: String
    var instructor: String
    var colorHex: String
    var iconName: String
    var creditHours: Int
    var semester: String
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \StudyTask.course)
    var tasks: [StudyTask] = []

    @Relationship(deleteRule: .cascade, inverse: \Exam.course)
    var exams: [Exam] = []

    @Relationship(deleteRule: .cascade, inverse: \StudySession.course)
    var sessions: [StudySession] = []

    init(
        id: UUID = UUID(),
        name: String,
        code: String,
        instructor: String = "",
        colorHex: String = "#4859E5",
        iconName: String = "book.closed.fill",
        creditHours: Int = 3,
        semester: String = "Fall 2026",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.code = code
        self.instructor = instructor
        self.colorHex = colorHex
        self.iconName = iconName
        self.creditHours = creditHours
        self.semester = semester
        self.createdAt = createdAt
    }

    var color: Color {
        Color(hex: colorHex)
    }

    var pendingTasksCount: Int {
        tasks.filter { !$0.isCompleted }.count
    }

    var completedTasksCount: Int {
        tasks.filter(\.isCompleted).count
    }

    var completionProgress: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(completedTasksCount) / Double(tasks.count)
    }

    var totalStudiedMinutes: Int {
        sessions.reduce(0) { $0 + $1.durationMinutes }
    }

    static let availableIcons: [String] = [
        "book.closed.fill",
        "laptopcomputer",
        "function",
        "atom",
        "brain.head.profile",
        "building.columns.fill",
        "chart.bar.doc.horizontal.fill",
        "globe.americas.fill",
        "paintbrush.fill",
        "music.note",
        "cross.case.fill",
        "leaf.fill"
    ]
}

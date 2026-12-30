import Foundation
import SwiftData
import SwiftUI

enum TaskPriority: Int, Codable, CaseIterable, Identifiable, Sendable {
    case low = 0
    case medium = 1
    case high = 2
    case urgent = 3

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        case .urgent: "Urgent"
        }
    }

    var color: Color {
        switch self {
        case .low: .secondary
        case .medium: .blue
        case .high: .orange
        case .urgent: .red
        }
    }

    var iconName: String {
        switch self {
        case .low: "arrow.down.circle"
        case .medium: "minus.circle"
        case .high: "exclamationmark.circle"
        case .urgent: "flame.fill"
        }
    }
}

enum TaskCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case assignment = "Assignment"
    case reading = "Reading"
    case project = "Project"
    case lab = "Lab"
    case review = "Review"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .assignment: "doc.text.fill"
        case .reading: "book.fill"
        case .project: "folder.fill"
        case .lab: "flask.fill"
        case .review: "sparkles"
        }
    }
}

@Model
final class StudyTask {
    var id: UUID
    var title: String
    var notes: String
    var dueDate: Date
    var estimatedMinutes: Int
    var priorityRaw: Int
    var categoryRaw: String
    var isCompleted: Bool
    var completedAt: Date?
    var reminderEnabled: Bool
    var reminderDate: Date?
    var createdAt: Date

    var course: Course?

    @Relationship(deleteRule: .nullify, inverse: \StudySession.task)
    var sessions: [StudySession] = []

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        dueDate: Date = Date().addingTimeInterval(86400),
        estimatedMinutes: Int = 45,
        priority: TaskPriority = .medium,
        category: TaskCategory = .assignment,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        reminderEnabled: Bool = false,
        reminderDate: Date? = nil,
        course: Course? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.estimatedMinutes = estimatedMinutes
        self.priorityRaw = priority.rawValue
        self.categoryRaw = category.rawValue
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.reminderEnabled = reminderEnabled
        self.reminderDate = reminderDate
        self.course = course
        self.createdAt = createdAt
    }

    var priority: TaskPriority {
        get { TaskPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var category: TaskCategory {
        get { TaskCategory(rawValue: categoryRaw) ?? .assignment }
        set { categoryRaw = newValue.rawValue }
    }

    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }
}

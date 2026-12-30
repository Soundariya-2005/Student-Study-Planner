import Foundation
import SwiftData

@Model
final class Exam {
    var id: UUID
    var title: String
    var examDate: Date
    var location: String
    var syllabusTopics: String
    var targetGrade: String
    var reminderEnabled: Bool
    var createdAt: Date

    var course: Course?

    init(
        id: UUID = UUID(),
        title: String,
        examDate: Date,
        location: String = "",
        syllabusTopics: String = "",
        targetGrade: String = "A",
        reminderEnabled: Bool = true,
        course: Course? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.examDate = examDate
        self.location = location
        self.syllabusTopics = syllabusTopics
        self.targetGrade = targetGrade
        self.reminderEnabled = reminderEnabled
        self.course = course
        self.createdAt = createdAt
    }

    var isUpcoming: Bool {
        examDate >= Date().startOfDay
    }
}

import Foundation
import SwiftData

@MainActor
enum SampleDataService {
    private static let seededKey = "hasSeededSampleData_v1"

    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }
        let descriptor = FetchDescriptor<Course>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else {
            UserDefaults.standard.set(true, forKey: seededKey)
            return
        }
        insertSampleData(context: context)
        UserDefaults.standard.set(true, forKey: seededKey)
    }

    static func resetAndSeed(context: ModelContext) {
        clearAll(context: context)
        insertSampleData(context: context)
        UserDefaults.standard.set(true, forKey: seededKey)
    }

    static func clearAll(context: ModelContext) {
        try? context.delete(model: StudySession.self)
        try? context.delete(model: StudyTask.self)
        try? context.delete(model: Exam.self)
        try? context.delete(model: Course.self)
        try? context.save()
    }

    private static func insertSampleData(context: ModelContext) {
        let now = Date()
        let calendar = Calendar.current

        let cs = Course(
            name: "Data Structures & Algorithms",
            code: "CS 301",
            instructor: "Dr. Elena Vance",
            colorHex: "#4859E5",
            iconName: "laptopcomputer",
            creditHours: 4,
            semester: "Fall 2026"
        )
        let math = Course(
            name: "Linear Algebra",
            code: "MATH 240",
            instructor: "Prof. Marcus Chen",
            colorHex: "#0D9488",
            iconName: "function",
            creditHours: 3,
            semester: "Fall 2026"
        )
        let bio = Course(
            name: "Cognitive Neuroscience",
            code: "NEUR 210",
            instructor: "Dr. Priya Nair",
            colorHex: "#E11D48",
            iconName: "brain.head.profile",
            creditHours: 3,
            semester: "Fall 2026"
        )
        let lit = Course(
            name: "Modern World Literature",
            code: "LIT 115",
            instructor: "Prof. Julian Brooks",
            colorHex: "#D97706",
            iconName: "book.closed.fill",
            creditHours: 3,
            semester: "Fall 2026"
        )

        [cs, math, bio, lit].forEach { context.insert($0) }

        let todayEvening = calendar.date(bySettingHour: 19, minute: 0, second: 0, of: now) ?? now
        let tomorrowNoon = calendar.date(byAdding: .day, value: 1, to: todayEvening) ?? now
        let inTwoDays = calendar.date(byAdding: .day, value: 2, to: todayEvening) ?? now
        let inFourDays = calendar.date(byAdding: .day, value: 4, to: todayEvening) ?? now
        let yesterday = calendar.date(byAdding: .day, value: -1, to: todayEvening) ?? now

        let tasks: [StudyTask] = [
            StudyTask(
                title: "Implement Red-Black Tree Insertion",
                notes: "Complete balancing cases and run unit tests for edge rotations.",
                dueDate: todayEvening,
                estimatedMinutes: 60,
                priority: .urgent,
                category: .assignment,
                course: cs
            ),
            StudyTask(
                title: "Eigenvalues Problem Set #5",
                notes: "Problems 1–12 in Chapter 5, show full characteristic polynomial steps.",
                dueDate: todayEvening,
                estimatedMinutes: 45,
                priority: .high,
                category: .assignment,
                course: math
            ),
            StudyTask(
                title: "Read Chapter 7: Synaptic Plasticity",
                notes: "Summarize LTP and LTD mechanisms for Thursday's seminar.",
                dueDate: tomorrowNoon,
                estimatedMinutes: 35,
                priority: .medium,
                category: .reading,
                course: bio
            ),
            StudyTask(
                title: "Draft Essay Outline on Magical Realism",
                notes: "Compare Borges and García Márquez narrative framing.",
                dueDate: inTwoDays,
                estimatedMinutes: 50,
                priority: .medium,
                category: .project,
                course: lit
            ),
            StudyTask(
                title: "Graph Traversal Lab Prep",
                notes: "Review BFS/DFS complexity proofs before lab check-off.",
                dueDate: inFourDays,
                estimatedMinutes: 30,
                priority: .low,
                category: .lab,
                course: cs
            ),
            StudyTask(
                title: "Matrix Diagonalization Practice",
                notes: "Completed warm-up exercises.",
                dueDate: yesterday,
                estimatedMinutes: 30,
                priority: .medium,
                category: .review,
                isCompleted: true,
                completedAt: yesterday,
                course: math
            )
        ]

        tasks.forEach { context.insert($0) }

        let exams: [Exam] = [
            Exam(
                title: "Midterm Exam: Trees & Graphs",
                examDate: calendar.date(byAdding: .day, value: 5, to: now) ?? now,
                location: "Engineering Hall 204",
                syllabusTopics: "AVL Trees, Red-Black Trees, Heaps, BFS, DFS, Dijkstra",
                targetGrade: "A",
                course: cs
            ),
            Exam(
                title: "Quiz 3: Vector Spaces & Eigenvalues",
                examDate: calendar.date(byAdding: .day, value: 9, to: now) ?? now,
                location: "Science Center 110",
                syllabusTopics: "Basis, Dimension, Rank-Nullity, Diagonalization",
                targetGrade: "A-",
                course: math
            )
        ]

        exams.forEach { context.insert($0) }

        let sessionOffsets: [(daysAgo: Int, minutes: Int, mode: FocusMode, course: Course)] = [
            (0, 25, .pomodoro, cs),
            (0, 25, .pomodoro, math),
            (1, 50, .deepWork, cs),
            (2, 25, .pomodoro, bio),
            (3, 50, .deepWork, math),
            (4, 25, .pomodoro, lit),
            (5, 50, .deepWork, cs),
            (6, 25, .pomodoro, bio)
        ]

        for entry in sessionOffsets {
            let date = calendar.date(byAdding: .day, value: -entry.daysAgo, to: now) ?? now
            let session = StudySession(
                durationMinutes: entry.minutes,
                completedAt: date,
                focusMode: entry.mode,
                course: entry.course
            )
            context.insert(session)
        }

        try? context.save()
    }
}

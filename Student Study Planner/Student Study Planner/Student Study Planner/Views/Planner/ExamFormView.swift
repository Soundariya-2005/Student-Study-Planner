import SwiftUI
import SwiftData

struct ExamFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Course.code) private var courses: [Course]

    var examToEdit: Exam?

    @State private var title = ""
    @State private var selectedCourse: Course?
    @State private var examDate = Date().addingTimeInterval(86400 * 7)
    @State private var location = ""
    @State private var syllabusTopics = ""
    @State private var targetGrade = "A"
    @State private var reminderEnabled = true

    init(examToEdit: Exam? = nil, preselectedCourse: Course? = nil) {
        self.examToEdit = examToEdit
        _selectedCourse = State(initialValue: preselectedCourse)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Exam Information") {
                    TextField("Title (e.g., Midterm Exam)", text: $title)
                    Picker("Course", selection: $selectedCourse) {
                        Text("General").tag(nil as Course?)
                        ForEach(courses) { course in
                            Text("\(course.code) · \(course.name)").tag(course as Course?)
                        }
                    }
                    DatePicker("Date & Time", selection: $examDate)
                    TextField("Location / Room", text: $location)
                }

                Section("Preparation") {
                    TextField("Syllabus Topics", text: $syllabusTopics, axis: .vertical)
                        .lineLimit(2...5)
                    TextField("Target Grade (e.g., A)", text: $targetGrade)
                    Toggle("Remind 1 Day Before", isOn: $reminderEnabled)
                }
            }
            .navigationTitle(examToEdit == nil ? "New Exam" : "Edit Exam")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(examToEdit == nil ? "Add" : "Save") {
                        saveExam()
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear(perform: loadExisting)
        }
    }

    private func loadExisting() {
        guard let exam = examToEdit else { return }
        title = exam.title
        selectedCourse = exam.course
        examDate = exam.examDate
        location = exam.location
        syllabusTopics = exam.syllabusTopics
        targetGrade = exam.targetGrade
        reminderEnabled = exam.reminderEnabled
    }

    private func saveExam() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let targetExam: Exam

        if let existing = examToEdit {
            existing.title = trimmedTitle
            existing.course = selectedCourse
            existing.examDate = examDate
            existing.location = location.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.syllabusTopics = syllabusTopics.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.targetGrade = targetGrade.trimmingCharacters(in: .whitespacesAndNewlines)
            existing.reminderEnabled = reminderEnabled
            targetExam = existing
        } else {
            let newExam = Exam(
                title: trimmedTitle,
                examDate: examDate,
                location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                syllabusTopics: syllabusTopics.trimmingCharacters(in: .whitespacesAndNewlines),
                targetGrade: targetGrade.trimmingCharacters(in: .whitespacesAndNewlines),
                reminderEnabled: reminderEnabled,
                course: selectedCourse
            )
            modelContext.insert(newExam)
            targetExam = newExam
        }

        try? modelContext.save()

        let examID = targetExam.id
        let courseCode = targetExam.course?.code
        let date = examDate
        let shouldRemind = reminderEnabled

        Task {
            if shouldRemind {
                await NotificationManager.shared.scheduleExamReminder(
                    examID: examID,
                    title: trimmedTitle,
                    courseCode: courseCode,
                    examDate: date
                )
            } else {
                NotificationManager.shared.cancelExamReminder(examID: examID)
            }
        }

        dismiss()
    }
}

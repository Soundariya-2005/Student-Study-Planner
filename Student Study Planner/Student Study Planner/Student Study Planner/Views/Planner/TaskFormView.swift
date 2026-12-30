import SwiftUI
import SwiftData

struct TaskFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Course.code) private var courses: [Course]

    var taskToEdit: StudyTask?

    @State private var title = ""
    @State private var notes = ""
    @State private var selectedCourse: Course?
    @State private var dueDate = Date().addingTimeInterval(3600 * 6)
    @State private var estimatedMinutes = 45
    @State private var priority: TaskPriority = .medium
    @State private var category: TaskCategory = .assignment
    @State private var reminderEnabled = false
    @State private var reminderDate = Date().addingTimeInterval(3600 * 4)

    init(taskToEdit: StudyTask? = nil, preselectedCourse: Course? = nil) {
        self.taskToEdit = taskToEdit
        _selectedCourse = State(initialValue: preselectedCourse)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task Details") {
                    TextField("Title (e.g., Chapter 4 Problem Set)", text: $title)
                    TextField("Notes or checklist", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }

                Section("Course & Type") {
                    Picker("Course", selection: $selectedCourse) {
                        Text("General / Unassigned").tag(nil as Course?)
                        ForEach(courses) { course in
                            Label(
                                "\(course.code) · \(course.name)",
                                systemImage: course.iconName
                            )
                            .tag(course as Course?)
                        }
                    }

                    Picker("Category", selection: $category) {
                        ForEach(TaskCategory.allCases) { item in
                            Label(item.rawValue, systemImage: item.iconName).tag(item)
                        }
                    }

                    Picker("Priority", selection: $priority) {
                        ForEach(TaskPriority.allCases) { item in
                            Label(item.label, systemImage: item.iconName).tag(item)
                        }
                    }
                }

                Section("Schedule & Estimate") {
                    DatePicker("Due Date", selection: $dueDate)
                    Stepper("Estimated: \(estimatedMinutes) min", value: $estimatedMinutes, in: 10...300, step: 5)
                }

                Section("Reminder") {
                    Toggle("Enable Reminder", isOn: $reminderEnabled.animation())
                    if reminderEnabled {
                        DatePicker("Remind Me", selection: $reminderDate, in: Date()...)
                    }
                }
            }
            .navigationTitle(taskToEdit == nil ? "New Study Task" : "Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(taskToEdit == nil ? "Add" : "Save") {
                        saveTask()
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear(perform: loadExisting)
        }
    }

    private func loadExisting() {
        guard let task = taskToEdit else { return }
        title = task.title
        notes = task.notes
        selectedCourse = task.course
        dueDate = task.dueDate
        estimatedMinutes = task.estimatedMinutes
        priority = task.priority
        category = task.category
        reminderEnabled = task.reminderEnabled
        reminderDate = task.reminderDate ?? task.dueDate.addingTimeInterval(-3600)
    }

    private func saveTask() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let targetTask: StudyTask
        if let existing = taskToEdit {
            existing.title = trimmedTitle
            existing.notes = trimmedNotes
            existing.course = selectedCourse
            existing.dueDate = dueDate
            existing.estimatedMinutes = estimatedMinutes
            existing.priority = priority
            existing.category = category
            existing.reminderEnabled = reminderEnabled
            existing.reminderDate = reminderEnabled ? reminderDate : nil
            targetTask = existing
        } else {
            let newTask = StudyTask(
                title: trimmedTitle,
                notes: trimmedNotes,
                dueDate: dueDate,
                estimatedMinutes: estimatedMinutes,
                priority: priority,
                category: category,
                reminderEnabled: reminderEnabled,
                reminderDate: reminderEnabled ? reminderDate : nil,
                course: selectedCourse
            )
            modelContext.insert(newTask)
            targetTask = newTask
        }

        try? modelContext.save()

        let taskID = targetTask.id
        let courseCode = targetTask.course?.code
        let notifyDate = reminderDate
        let shouldRemind = reminderEnabled

        Task {
            if shouldRemind {
                await NotificationManager.shared.scheduleTaskReminder(
                    taskID: taskID,
                    title: trimmedTitle,
                    courseCode: courseCode,
                    at: notifyDate
                )
            } else {
                NotificationManager.shared.cancelTaskReminder(taskID: taskID)
            }
        }

        dismiss()
    }
}

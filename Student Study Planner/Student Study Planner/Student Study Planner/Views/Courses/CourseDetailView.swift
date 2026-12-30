import SwiftUI
import SwiftData

struct CourseDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let course: Course

    @State private var showingEditCourse = false
    @State private var showingAddTask = false
    @State private var showingAddExam = false
    @State private var taskToEdit: StudyTask?

    private var sortedTasks: [StudyTask] {
        course.tasks.sorted { lhs, rhs in
            if lhs.isCompleted != rhs.isCompleted {
                return !lhs.isCompleted
            }
            return lhs.dueDate < rhs.dueDate
        }
    }

    private var sortedExams: [Exam] {
        course.exams.sorted { $0.examDate < $1.examDate }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    Image(systemName: course.iconName)
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 50, height: 50)
                        .background(course.color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 3) {
                        Text(course.code)
                            .font(.caption.bold())
                            .foregroundStyle(course.color)
                        Text(course.name)
                            .font(.headline)
                        if !course.instructor.isEmpty {
                            Text(course.instructor)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.vertical, 4)

                HStack {
                    metricItem(title: "Pending", value: "\(course.pendingTasksCount)")
                    Divider()
                    metricItem(title: "Completed", value: "\(course.completedTasksCount)")
                    Divider()
                    metricItem(title: "Studied", value: "\(course.totalStudiedMinutes)m")
                }
                .padding(.vertical, 4)
            }

            Section {
                if sortedExams.isEmpty {
                    Text("No exams scheduled")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(sortedExams) { exam in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(exam.title)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(exam.examDate.countdownBadge)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(course.color)
                            }
                            Text(exam.examDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if !exam.syllabusTopics.isEmpty {
                                Text(exam.syllabusTopics)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            } header: {
                HStack {
                    Text("Exams")
                    Spacer()
                    Button("Add") { showingAddExam = true }
                        .font(.caption.weight(.semibold))
                }
            }

            Section {
                if sortedTasks.isEmpty {
                    Text("No tasks for this course yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(sortedTasks) { task in
                        TaskRowView(task: task) {
                            withAnimation(.snappy) {
                                task.isCompleted.toggle()
                                task.completedAt = task.isCompleted ? Date() : nil
                                try? modelContext.save()
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { taskToEdit = task }
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(task)
                                try? modelContext.save()
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Tasks")
                    Spacer()
                    Button("Add") { showingAddTask = true }
                        .font(.caption.weight(.semibold))
                }
            }

            Section {
                Button(role: .destructive) {
                    modelContext.delete(course)
                    try? modelContext.save()
                    dismiss()
                } label: {
                    Label("Delete Course", systemImage: "trash")
                }
            }
        }
        .navigationTitle(course.code)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEditCourse = true }
            }
        }
        .sheet(isPresented: $showingEditCourse) {
            CourseFormView(courseToEdit: course)
        }
        .sheet(isPresented: $showingAddTask) {
            TaskFormView(preselectedCourse: course)
        }
        .sheet(isPresented: $showingAddExam) {
            ExamFormView(preselectedCourse: course)
        }
        .sheet(item: $taskToEdit) { task in
            TaskFormView(taskToEdit: task)
        }
    }

    private func metricItem(title: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.headline.monospacedDigit())
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

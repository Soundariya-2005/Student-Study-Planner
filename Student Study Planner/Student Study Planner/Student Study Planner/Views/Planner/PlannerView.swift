import SwiftUI
import SwiftData

struct PlannerView: View {
    enum TaskFilter: String, CaseIterable, Identifiable {
        case pending = "Pending"
        case all = "All"
        case completed = "Completed"
        var id: String { rawValue }
    }

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StudyTask.dueDate) private var tasks: [StudyTask]
    @Query(sort: \Exam.examDate) private var exams: [Exam]
    @Query(sort: \Course.code) private var courses: [Course]

    @State private var filter: TaskFilter = .pending
    @State private var selectedCourse: Course?
    @State private var searchText = ""

    @State private var showingAddTask = false
    @State private var showingAddExam = false
    @State private var taskToEdit: StudyTask?
    @State private var examToEdit: Exam?

    var onStartFocusForTask: (StudyTask) -> Void

    private var filteredTasks: [StudyTask] {
        tasks.filter { task in
            let matchesStatus: Bool = switch filter {
            case .pending: !task.isCompleted
            case .completed: task.isCompleted
            case .all: true
            }

            let matchesCourse = selectedCourse == nil || task.course?.id == selectedCourse?.id
            let matchesSearch = searchText.isEmpty ||
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.notes.localizedCaseInsensitiveContains(searchText) ||
                (task.course?.code.localizedCaseInsensitiveContains(searchText) ?? false)

            return matchesStatus && matchesCourse && matchesSearch
        }
    }

    private var filteredExams: [Exam] {
        exams.filter { exam in
            let matchesCourse = selectedCourse == nil || exam.course?.id == selectedCourse?.id
            let matchesSearch = searchText.isEmpty ||
                exam.title.localizedCaseInsensitiveContains(searchText) ||
                exam.syllabusTopics.localizedCaseInsensitiveContains(searchText)
            return exam.isUpcoming && matchesCourse && matchesSearch
        }
    }

    private var overdueTasks: [StudyTask] {
        filteredTasks.filter { $0.isOverdue }
    }

    private var todayTasks: [StudyTask] {
        filteredTasks.filter { !$0.isOverdue && $0.dueDate.isToday }
    }

    private var tomorrowTasks: [StudyTask] {
        filteredTasks.filter { !$0.isOverdue && $0.dueDate.isTomorrow }
    }

    private var laterTasks: [StudyTask] {
        filteredTasks.filter { !$0.isOverdue && !$0.dueDate.isToday && !$0.dueDate.isTomorrow }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Filter", selection: $filter) {
                        ForEach(TaskFilter.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                }

                if !filteredExams.isEmpty {
                    Section("Upcoming Exams") {
                        ForEach(filteredExams) { exam in
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(exam.course?.color ?? .accentColor)
                                    .frame(width: 4)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(exam.title)
                                        .font(.subheadline.weight(.semibold))
                                    HStack(spacing: 8) {
                                        if let course = exam.course {
                                            Text(course.code)
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(course.color)
                                        }
                                        Text(exam.examDate.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text(exam.examDate.countdownBadge)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(exam.examDate.daysFromToday() <= 3 ? .red : .secondary)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { examToEdit = exam }
                            .swipeActions {
                                Button(role: .destructive) {
                                    NotificationManager.shared.cancelExamReminder(examID: exam.id)
                                    modelContext.delete(exam)
                                    try? modelContext.save()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }

                if filteredTasks.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "No Study Tasks",
                            systemImage: "checklist",
                            description: Text("Tap + to add an assignment, reading, or exam.")
                        )
                    }
                } else {
                    taskSection(title: "Overdue", items: overdueTasks)
                    taskSection(title: "Today", items: todayTasks)
                    taskSection(title: "Tomorrow", items: tomorrowTasks)
                    taskSection(title: "Upcoming & Other", items: laterTasks)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Planner")
            .searchable(text: $searchText, prompt: "Search tasks or exams")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button("All Courses") { selectedCourse = nil }
                        Divider()
                        ForEach(courses) { course in
                            Button {
                                selectedCourse = course
                            } label: {
                                HStack {
                                    Text("\(course.code) · \(course.name)")
                                    if selectedCourse?.id == course.id {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Label(
                            selectedCourse?.code ?? "All",
                            systemImage: selectedCourse == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill"
                        )
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingAddTask = true
                        } label: {
                            Label("New Study Task", systemImage: "checklist")
                        }
                        Button {
                            showingAddExam = true
                        } label: {
                            Label("New Exam", systemImage: "graduationcap")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                TaskFormView(preselectedCourse: selectedCourse)
            }
            .sheet(isPresented: $showingAddExam) {
                ExamFormView(preselectedCourse: selectedCourse)
            }
            .sheet(item: $taskToEdit) { task in
                TaskFormView(taskToEdit: task)
            }
            .sheet(item: $examToEdit) { exam in
                ExamFormView(examToEdit: exam)
            }
        }
    }

    @ViewBuilder
    private func taskSection(title: String, items: [StudyTask]) -> some View {
        if !items.isEmpty {
            Section(title) {
                ForEach(items) { task in
                    TaskRowView(
                        task: task,
                        onToggle: { toggleTask(task) },
                        onStartFocus: { onStartFocusForTask(task) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { taskToEdit = task }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            NotificationManager.shared.cancelTaskReminder(taskID: task.id)
                            modelContext.delete(task)
                            try? modelContext.save()
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    private func toggleTask(_ task: StudyTask) {
        withAnimation(.snappy) {
            task.isCompleted.toggle()
            task.completedAt = task.isCompleted ? Date() : nil
            if task.isCompleted {
                NotificationManager.shared.cancelTaskReminder(taskID: task.id)
            }
            try? modelContext.save()
        }
    }
}

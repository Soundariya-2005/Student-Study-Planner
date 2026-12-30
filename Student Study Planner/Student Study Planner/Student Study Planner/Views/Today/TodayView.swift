import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StudyTask.dueDate) private var tasks: [StudyTask]
    @Query(sort: \Exam.examDate) private var exams: [Exam]
    @Query(sort: \StudySession.completedAt, order: .reverse) private var sessions: [StudySession]

    @AppStorage("dailyStudyGoalMinutes") private var dailyGoalMinutes: Int = 120

    @State private var showingAddTask = false
    @State private var showingSettings = false
    @State private var taskToEdit: StudyTask?

    var onStartFocusForTask: (StudyTask) -> Void
    var onOpenFocusTab: () -> Void

    private var todayMinutes: Int {
        sessions
            .filter { $0.completedAt.isToday }
            .reduce(0) { $0 + $1.durationMinutes }
    }

    private var todayProgress: Double {
        guard dailyGoalMinutes > 0 else { return 0 }
        return Double(todayMinutes) / Double(dailyGoalMinutes)
    }

    private var dueTodayOrOverdue: [StudyTask] {
        tasks.filter { !$0.isCompleted && ($0.dueDate.isToday || $0.isOverdue) }
    }

    private var upcomingTasks: [StudyTask] {
        tasks.filter { !$0.isCompleted && !$0.dueDate.isToday && !$0.isOverdue }
            .prefix(5)
            .map { $0 }
    }

    private var completedTodayCount: Int {
        tasks.filter { $0.isCompleted && ($0.completedAt?.isToday ?? false) }.count
    }

    private var upcomingExams: [Exam] {
        exams.filter(\.isUpcoming)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Good Evening"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    dailySummaryCard
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                if !upcomingExams.isEmpty {
                    Section("Upcoming Exams") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(upcomingExams) { exam in
                                    examCard(exam)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .listRowBackground(Color.clear)
                    }
                }

                Section {
                    if dueTodayOrOverdue.isEmpty {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.title2)
                                .foregroundStyle(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("All caught up for today!")
                                    .font(.subheadline.weight(.semibold))
                                Text("Start a focus session or review upcoming tasks.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                    } else {
                        ForEach(dueTodayOrOverdue) { task in
                            taskRow(task)
                        }
                    }
                } header: {
                    Text("Due Today & Overdue")
                }

                if !upcomingTasks.isEmpty {
                    Section("Up Next") {
                        ForEach(upcomingTasks) { task in
                            taskRow(task)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddTask = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Add Study Task")
                }
            }
            .sheet(isPresented: $showingAddTask) {
                TaskFormView()
            }
            .sheet(item: $taskToEdit) { task in
                TaskFormView(taskToEdit: task)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    private var dailySummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.title2.bold())
                    Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                ZStack {
                    ProgressRingView(progress: todayProgress, lineWidth: 8, tint: .accentColor)
                        .frame(width: 66, height: 66)
                    VStack(spacing: 0) {
                        Text("\(Int(min(todayProgress, 1.0) * 100))%")
                            .font(.caption.bold().monospacedDigit())
                        Text("Goal")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Divider()

            HStack(spacing: 16) {
                statPill(
                    icon: "clock.fill",
                    value: "\(todayMinutes)/\(dailyGoalMinutes)m",
                    label: "Studied",
                    color: .accentColor
                )

                statPill(
                    icon: "checkmark.circle.fill",
                    value: "\(completedTodayCount)",
                    label: "Done Today",
                    color: .green
                )

                Spacer()

                Button(action: onOpenFocusTab) {
                    Label("Focus", systemImage: "play.fill")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.accentColor, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func statPill(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.subheadline)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.subheadline.bold().monospacedDigit())
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func examCard(_ exam: Exam) -> some View {
        let color = exam.course?.color ?? .accentColor
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(exam.course?.code ?? "EXAM")
                    .font(.caption2.bold())
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(color.opacity(0.16), in: Capsule())
                    .foregroundStyle(color)
                Spacer()
                Text(exam.examDate.countdownBadge)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(exam.examDate.daysFromToday() <= 3 ? .red : .secondary)
            }

            Text(exam.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)

            if !exam.location.isEmpty {
                Label(exam.location, systemImage: "mappin.and.ellipse")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(12)
        .frame(width: 210, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func taskRow(_ task: StudyTask) -> some View {
        TaskRowView(
            task: task,
            onToggle: { toggleTask(task) },
            onStartFocus: { onStartFocusForTask(task) }
        )
        .contentShape(Rectangle())
        .onTapGesture { taskToEdit = task }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                deleteTask(task)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button {
                toggleTask(task)
            } label: {
                Label(task.isCompleted ? "Undo" : "Complete", systemImage: "checkmark")
            }
            .tint(.green)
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

    private func deleteTask(_ task: StudyTask) {
        NotificationManager.shared.cancelTaskReminder(taskID: task.id)
        modelContext.delete(task)
        try? modelContext.save()
    }
}

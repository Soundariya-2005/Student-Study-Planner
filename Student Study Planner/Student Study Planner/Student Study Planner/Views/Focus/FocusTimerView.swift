import SwiftUI
import SwiftData

struct FocusTimerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Course.code) private var courses: [Course]
    @Query(filter: #Predicate<StudyTask> { !$0.isCompleted }, sort: \StudyTask.dueDate)
    private var pendingTasks: [StudyTask]
    @Query(sort: \StudySession.completedAt, order: .reverse)
    private var recentSessions: [StudySession]

    @Bindable var timerManager: FocusTimerManager
    @State private var customMinutes: Int = 25
    @State private var showingCompletionBanner = false
    @State private var lastLoggedMinutes = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    Picker("Focus Mode", selection: Binding(
                        get: { timerManager.mode },
                        set: { newMode in
                            timerManager.selectMode(newMode)
                            customMinutes = newMode.defaultMinutes
                        }
                    )) {
                        ForEach(FocusMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    ZStack {
                        ProgressRingView(
                            progress: timerManager.progress,
                            lineWidth: 16,
                            tint: timerManager.selectedCourse?.color ?? .accentColor
                        )
                        .frame(width: 240, height: 240)

                        VStack(spacing: 8) {
                            Label(timerManager.mode.rawValue, systemImage: timerManager.mode.iconName)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)

                            Text(timerManager.formattedRemaining)
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .monospacedDigit()

                            if let course = timerManager.selectedCourse {
                                Text(course.code)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 3)
                                    .background(course.color.opacity(0.14), in: Capsule())
                                    .foregroundStyle(course.color)
                            }
                        }
                    }
                    .padding(.vertical, 8)

                    if !timerManager.isRunning {
                        Stepper("Duration: \(customMinutes) min", value: $customMinutes, in: 5...120, step: 5)
                            .onChange(of: customMinutes) { _, newValue in
                                timerManager.setDuration(minutes: newValue)
                            }
                            .padding(.horizontal, 24)
                    }

                    HStack(spacing: 18) {
                        Button {
                            timerManager.reset()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.title3.weight(.semibold))
                                .frame(width: 52, height: 52)
                                .background(Color(.secondarySystemGroupedBackground), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Reset timer")

                        Button {
                            timerManager.toggle()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: timerManager.isRunning ? "pause.fill" : "play.fill")
                                Text(timerManager.isRunning ? "Pause" : "Start")
                                    .fontWeight(.semibold)
                            }
                            .font(.title3)
                            .frame(width: 150, height: 54)
                            .background(timerManager.selectedCourse?.color ?? Color.accentColor, in: Capsule())
                            .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)

                        if timerManager.mode.isStudySession &&
                            timerManager.remainingSeconds < timerManager.totalSeconds {
                            Button {
                                timerManager.finishEarlyAndLog()
                            } label: {
                                Image(systemName: "checkmark")
                                    .font(.title3.weight(.semibold))
                                    .frame(width: 52, height: 52)
                                    .background(Color.green.opacity(0.16), in: Circle())
                                    .foregroundStyle(.green)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Finish and log session")
                        }
                    }

                    if showingCompletionBanner {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text("Logged \(lastLoggedMinutes) min study session!")
                                .font(.subheadline.weight(.medium))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.green.opacity(0.12), in: Capsule())
                        .transition(.scale.combined(with: .opacity))
                    }

                    VStack(spacing: 12) {
                        HStack {
                            Text("Course")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Picker("Course", selection: $timerManager.selectedCourse) {
                                Text("General Study").tag(nil as Course?)
                                ForEach(courses) { course in
                                    Text("\(course.code) · \(course.name)").tag(course as Course?)
                                }
                            }
                            .labelsHidden()
                        }

                        Divider()

                        HStack {
                            Text("Linked Task")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Picker("Task", selection: $timerManager.selectedTask) {
                                Text("None").tag(nil as StudyTask?)
                                ForEach(pendingTasks) { task in
                                    Text(task.title).tag(task as StudyTask?)
                                }
                            }
                            .labelsHidden()
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal)

                    if !recentSessions.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Recent Sessions")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(recentSessions.prefix(5)) { session in
                                HStack {
                                    Circle()
                                        .fill(session.course?.color ?? .accentColor)
                                        .frame(width: 10, height: 10)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(session.course?.code ?? session.focusMode.rawValue)
                                            .font(.subheadline.weight(.semibold))
                                        if let task = session.task {
                                            Text(task.title)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(session.durationMinutes) min")
                                            .font(.subheadline.bold().monospacedDigit())
                                        Text(session.completedAt.relativeDayLabel)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Focus")
            .onAppear {
                customMinutes = timerManager.totalSeconds / 60
                timerManager.onSessionCompleted = { minutes, mode, course, task in
                    let session = StudySession(
                        durationMinutes: minutes,
                        completedAt: Date(),
                        focusMode: mode,
                        course: course,
                        task: task
                    )
                    modelContext.insert(session)
                    try? modelContext.save()
                    lastLoggedMinutes = minutes
                    withAnimation(.snappy) {
                        showingCompletionBanner = true
                    }
                    Task {
                        try? await Task.sleep(for: .seconds(3))
                        withAnimation { showingCompletionBanner = false }
                    }
                }
            }
        }
    }
}

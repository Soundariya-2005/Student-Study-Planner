import SwiftUI

struct TaskRowView: View {
    let task: StudyTask
    let onToggle: () -> Void
    var onStartFocus: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? .green : (task.course?.color ?? .accentColor))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(task.title)
                        .font(.body.weight(.medium))
                        .strikethrough(task.isCompleted, color: .secondary)
                        .foregroundStyle(task.isCompleted ? .secondary : .primary)
                        .lineLimit(2)

                    Spacer(minLength: 4)

                    if task.priority == .high || task.priority == .urgent, !task.isCompleted {
                        Image(systemName: task.priority.iconName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(task.priority.color)
                    }
                }

                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    if let course = task.course {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(course.color)
                                .frame(width: 7, height: 7)
                            Text(course.code)
                                .font(.caption2.weight(.semibold))
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(course.color.opacity(0.12), in: Capsule())
                        .foregroundStyle(course.color)
                    }

                    Label(task.dueDate.relativeDayLabel, systemImage: "calendar")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(task.isOverdue ? .red : .secondary)

                    Label("\(task.estimatedMinutes)m", systemImage: "clock")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    if task.reminderEnabled {
                        Image(systemName: "bell.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                }
            }

            if let onStartFocus, !task.isCompleted {
                Button(action: onStartFocus) {
                    Image(systemName: "play.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color.accentColor.opacity(0.85))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Start focus session for \(task.title)")
            }
        }
        .padding(.vertical, 4)
    }
}

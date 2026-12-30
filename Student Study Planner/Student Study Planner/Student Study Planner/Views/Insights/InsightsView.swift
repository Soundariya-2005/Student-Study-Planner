import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Query(sort: \StudySession.completedAt, order: .reverse) private var sessions: [StudySession]
    @Query private var tasks: [StudyTask]
    @Query(sort: \Course.code) private var courses: [Course]

    private struct DailyMinutes: Identifiable {
        let date: Date
        let minutes: Int
        var id: Date { date }
    }

    private var last7Days: [DailyMinutes] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let total = sessions
                .filter { calendar.isDate($0.completedAt, inSameDayAs: day) }
                .reduce(0) { $0 + $1.durationMinutes }
            return DailyMinutes(date: day, minutes: total)
        }
    }

    private var weeklyMinutes: Int {
        last7Days.reduce(0) { $0 + $1.minutes }
    }

    private var completionRate: Int {
        guard !tasks.isEmpty else { return 0 }
        let completed = tasks.filter(\.isCompleted).count
        return Int((Double(completed) / Double(tasks.count)) * 100)
    }

    private var studyStreakDays: Int {
        let calendar = Calendar.current
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())

        while true {
            let hasSession = sessions.contains { calendar.isDate($0.completedAt, inSameDayAs: checkDate) }
            if hasSession {
                streak += 1
                guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
            } else if streak == 0 {
                // Allow today to not have a session yet if yesterday did
                guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
                let yesterdayHasSession = sessions.contains { calendar.isDate($0.completedAt, inSameDayAs: checkDate) }
                if !yesterdayHasSession { break }
            } else {
                break
            }
        }
        return streak
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        kpiCard(
                            title: "7-Day Study",
                            value: formattedHours(weeklyMinutes),
                            icon: "clock.fill",
                            color: .accentColor
                        )
                        kpiCard(
                            title: "Streak",
                            value: "\(studyStreakDays)d",
                            icon: "flame.fill",
                            color: .orange
                        )
                        kpiCard(
                            title: "Tasks Done",
                            value: "\(completionRate)%",
                            icon: "checkmark.seal.fill",
                            color: .green
                        )
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Weekly Study Activity")
                            .font(.headline)

                        Chart(last7Days) { entry in
                            BarMark(
                                x: .value("Day", entry.date, unit: .day),
                                y: .value("Minutes", entry.minutes)
                            )
                            .foregroundStyle(Color.accentColor.gradient)
                            .cornerRadius(6)
                        }
                        .chartXAxis {
                            AxisMarks(values: .stride(by: .day)) { value in
                                AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                            }
                        }
                        .frame(height: 190)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Time by Course")
                            .font(.headline)

                        if courses.isEmpty {
                            Text("Add courses and log focus sessions to see your breakdown.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        } else {
                            let maxMinutes = max(courses.map(\.totalStudiedMinutes).max() ?? 1, 1)
                            ForEach(courses.sorted { $0.totalStudiedMinutes > $1.totalStudiedMinutes }) { course in
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text("\(course.code) · \(course.name)")
                                            .font(.subheadline.weight(.medium))
                                            .lineLimit(1)
                                        Spacer()
                                        Text("\(course.totalStudiedMinutes)m")
                                            .font(.subheadline.bold().monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }
                                    GeometryReader { proxy in
                                        let ratio = Double(course.totalStudiedMinutes) / Double(maxMinutes)
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(course.color.opacity(0.16))
                                            .overlay(alignment: .leading) {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .fill(course.color)
                                                    .frame(width: max(proxy.size.width * ratio, course.totalStudiedMinutes > 0 ? 8 : 0))
                                            }
                                    }
                                    .frame(height: 8)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Insights")
        }
    }

    private func kpiCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.headline)
            Text(value)
                .font(.title2.bold().monospacedDigit())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func formattedHours(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }
}

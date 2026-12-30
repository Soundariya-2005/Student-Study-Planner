import Foundation
import SwiftUI

@MainActor
@Observable
final class FocusTimerManager {
    var mode: FocusMode = .pomodoro
    var totalSeconds: Int = FocusMode.pomodoro.defaultMinutes * 60
    var remainingSeconds: Int = FocusMode.pomodoro.defaultMinutes * 60
    var isRunning: Bool = false
    var selectedCourse: Course?
    var selectedTask: StudyTask?

    private var tickerTask: Task<Void, Never>?
    var onSessionCompleted: ((Int, FocusMode, Course?, StudyTask?) -> Void)?

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        let elapsed = totalSeconds - remainingSeconds
        return min(max(Double(elapsed) / Double(totalSeconds), 0), 1)
    }

    var formattedRemaining: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func selectMode(_ newMode: FocusMode) {
        stop()
        mode = newMode
        setDuration(minutes: newMode.defaultMinutes)
    }

    func setDuration(minutes: Int) {
        stop()
        let clamped = max(1, min(minutes, 180))
        totalSeconds = clamped * 60
        remainingSeconds = totalSeconds
    }

    func toggle() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func start() {
        guard !isRunning else { return }
        if remainingSeconds <= 0 {
            remainingSeconds = totalSeconds
        }
        isRunning = true
        tickerTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.isRunning {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, self.isRunning else { break }
                if self.remainingSeconds > 0 {
                    self.remainingSeconds -= 1
                }
                if self.remainingSeconds == 0 {
                    self.completeSession()
                    break
                }
            }
        }
    }

    func pause() {
        isRunning = false
        tickerTask?.cancel()
        tickerTask = nil
    }

    func reset() {
        stop()
        remainingSeconds = totalSeconds
    }

    func finishEarlyAndLog() {
        let elapsedMinutes = max(1, (totalSeconds - remainingSeconds) / 60)
        stop()
        remainingSeconds = totalSeconds
        if mode.isStudySession {
            onSessionCompleted?(elapsedMinutes, mode, selectedCourse, selectedTask)
        }
    }

    private func stop() {
        isRunning = false
        tickerTask?.cancel()
        tickerTask = nil
    }

    private func completeSession() {
        stop()
        let completedMinutes = max(1, totalSeconds / 60)
        let currentMode = mode
        let course = selectedCourse
        let task = selectedTask
        remainingSeconds = totalSeconds
        if currentMode.isStudySession {
            onSessionCompleted?(completedMinutes, currentMode, course, task)
        }
    }
}

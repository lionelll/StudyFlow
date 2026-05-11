// TimerViewModel.swift
// Target: StudyFlow
// 番茄钟计时核心 ViewModel

import SwiftUI
import Combine

@MainActor
final class TimerViewModel: ObservableObject {
    @Published var timerState: TimerState
    @Published var currentSubject: Subject?
    @Published var displaySeconds: TimeInterval = 0

    private var timer: AnyCancellable?
    private let storage = SharedStorage.shared
    private var settings: PomodoroSettings { storage.loadSettings() }

    var progress: Double {
        guard timerState.phase.isActive || timerState.phase == .paused else { return 0 }
        let total = totalSecondsForCurrentPhase
        guard total > 0 else { return 0 }
        return 1.0 - (displaySeconds / total)
    }

    var timeString: String {
        let mins = Int(displaySeconds) / 60
        let secs = Int(displaySeconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    private var totalSecondsForCurrentPhase: TimeInterval {
        switch timerState.phase {
        case .focusing: return TimeInterval(settings.focusMinutes * 60)
        case .shortBreak: return TimeInterval(settings.shortBreakMinutes * 60)
        case .longBreak: return TimeInterval(settings.longBreakMinutes * 60)
        default: return TimeInterval(settings.focusMinutes * 60)
        }
    }

    init() {
        self.timerState = SharedStorage.shared.loadTimerState()

        // 恢复状态
        if let subjectId = timerState.currentSubjectId {
            currentSubject = SharedStorage.shared.subject(for: subjectId)
        }

        if timerState.phase.isActive {
            restoreTimer()
        } else if timerState.phase == .paused {
            displaySeconds = timerState.pausedRemainingSeconds ?? 0
        } else {
            displaySeconds = TimeInterval(settings.focusMinutes * 60)
        }
    }

    // MARK: - 科目选择

    func selectSubject(_ subject: Subject) {
        currentSubject = subject
        timerState.currentSubjectId = subject.id
        saveState()
    }

    // MARK: - 计时控制

    func startFocus() {
        guard let subject = currentSubject else { return }

        let duration = TimeInterval(settings.focusMinutes * 60)
        let now = Date()

        timerState.phase = .focusing
        timerState.currentSubjectId = subject.id
        timerState.startTime = now
        timerState.endTime = now.addingTimeInterval(duration)
        timerState.pausedRemainingSeconds = nil

        displaySeconds = duration
        saveState()
        startTimerTick()

        NotificationService.shared.schedulePhaseEnd(
            phase: .focusing,
            after: duration
        )
    }

    func pause() {
        guard timerState.phase.isActive else { return }
        let remaining = timerState.endTime?.timeIntervalSinceNow ?? 0

        timerState.phase = .paused
        timerState.pausedRemainingSeconds = max(0, remaining)
        timerState.endTime = nil

        displaySeconds = timerState.pausedRemainingSeconds ?? 0
        stopTimerTick()
        saveState()

        NotificationService.shared.cancelPhaseEnd()
    }

    func resume() {
        guard timerState.phase == .paused,
              let remaining = timerState.pausedRemainingSeconds else { return }

        let previousStartTime = timerState.startTime
        timerState.phase = .focusing
        timerState.startTime = previousStartTime
        timerState.endTime = Date().addingTimeInterval(remaining)
        timerState.pausedRemainingSeconds = nil

        displaySeconds = remaining
        saveState()
        startTimerTick()

        NotificationService.shared.schedulePhaseEnd(
            phase: .focusing,
            after: remaining
        )
    }

    func skip() {
        if timerState.phase == .focusing {
            // 跳过专注 = 完成一个番茄
            completeFocusPhase()
        } else if timerState.phase.isBreak {
            // 跳过休息 = 开始新专注
            startNextFocus()
        }
    }

    func stop() {
        // 如果在专注中停止，记录一个不完整的 session
        if timerState.phase == .focusing || timerState.phase == .paused {
            if let subjectId = timerState.currentSubjectId,
               let startTime = timerState.startTime {
                let session = PomodoroSession(
                    subjectId: subjectId,
                    startTime: startTime,
                    endTime: Date(),
                    plannedDuration: TimeInterval(settings.focusMinutes * 60),
                    actualDuration: Date().timeIntervalSince(startTime),
                    isCompleted: false
                )
                storage.appendSession(session)
            }
        }

        resetToIdle()
    }

    // MARK: - 内部逻辑

    private func completeFocusPhase() {
        guard let subjectId = timerState.currentSubjectId,
              let startTime = timerState.startTime else { return }

        // 记录完成的 session
        let session = PomodoroSession(
            subjectId: subjectId,
            startTime: startTime,
            endTime: Date(),
            plannedDuration: TimeInterval(settings.focusMinutes * 60),
            actualDuration: Date().timeIntervalSince(startTime),
            isCompleted: true
        )
        storage.appendSession(session)

        timerState.completedPomodoros += 1
        timerState.sessionPomodoroCount += 1

        // 检查是否达成今日目标
        let todayCount = storage.sessionsToday().filter { $0.isCompleted }.count
        if todayCount >= settings.dailyGoal {
            NotificationService.shared.notifyGoalReached(streak: storage.computeStreak())
        }

        // 进入休息
        let isLongBreak = timerState.sessionPomodoroCount % settings.pomodorosPerLongBreak == 0
        startBreak(isLong: isLongBreak)
    }

    private func startBreak(isLong: Bool) {
        let duration = TimeInterval((isLong ? settings.longBreakMinutes : settings.shortBreakMinutes) * 60)
        let now = Date()

        timerState.phase = isLong ? .longBreak : .shortBreak
        timerState.startTime = now
        timerState.endTime = now.addingTimeInterval(duration)

        displaySeconds = duration
        saveState()
        startTimerTick()

        NotificationService.shared.schedulePhaseEnd(
            phase: timerState.phase,
            after: duration
        )
    }

    private func startNextFocus() {
        if settings.autoStartNextPomodoro {
            startFocus()
        } else {
            timerState.phase = .idle
            timerState.startTime = nil
            timerState.endTime = nil
            displaySeconds = TimeInterval(settings.focusMinutes * 60)
            saveState()
            stopTimerTick()
        }
    }

    private func resetToIdle() {
        stopTimerTick()
        timerState = .idle
        timerState.currentSubjectId = currentSubject?.id
        displaySeconds = TimeInterval(settings.focusMinutes * 60)
        saveState()

        NotificationService.shared.cancelPhaseEnd()
    }

    // MARK: - Timer Tick

    private func startTimerTick() {
        stopTimerTick()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopTimerTick() {
        timer?.cancel()
        timer = nil
    }

    private func tick() {
        guard let endTime = timerState.endTime else { return }
        let remaining = endTime.timeIntervalSinceNow

        if remaining <= 0 {
            // 时间到
            displaySeconds = 0
            if timerState.phase == .focusing {
                completeFocusPhase()
            } else if timerState.phase.isBreak {
                startNextFocus()
            }
        } else {
            displaySeconds = remaining
        }
    }

    private func restoreTimer() {
        guard let endTime = timerState.endTime else { return }
        let remaining = endTime.timeIntervalSinceNow

        if remaining <= 0 {
            // 已经过了结束时间
            if timerState.phase == .focusing {
                completeFocusPhase()
            } else {
                startNextFocus()
            }
        } else {
            displaySeconds = remaining
            startTimerTick()
        }
    }

    private func saveState() {
        storage.saveTimerState(timerState)
        storage.notifyWidgetReload()
    }
}

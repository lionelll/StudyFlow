// PomodoroIntents.swift
// Target: StudyFlowWidget
// AppIntent 交互按钮

import AppIntents
import WidgetKit

struct StartPomodoroIntent: AppIntent {
    static var title: LocalizedStringResource = "开始番茄钟"
    static var description: IntentDescription = "开始一个新的番茄钟"

    func perform() async throws -> some IntentResult {
        let storage = SharedStorage.shared
        let settings = storage.loadSettings()
        var state = storage.loadTimerState()

        guard state.phase == .idle || state.phase.isBreak else {
            return .result()
        }

        // 如果没有选择科目，用第一个活跃科目
        if state.currentSubjectId == nil {
            let subjects = storage.loadSubjects().filter { !$0.isArchived }
            state.currentSubjectId = subjects.first?.id
        }

        let duration = TimeInterval(settings.focusMinutes * 60)
        let now = Date()

        state.phase = .focusing
        state.startTime = now
        state.endTime = now.addingTimeInterval(duration)
        state.pausedRemainingSeconds = nil

        storage.saveTimerState(state)
        storage.notifyWidgetReload()

        NotificationHelper.schedulePhaseEnd(phase: .focusing, after: duration)

        return .result()
    }
}

struct PausePomodoroIntent: AppIntent {
    static var title: LocalizedStringResource = "暂停番茄钟"
    static var description: IntentDescription = "暂停当前番茄钟"

    func perform() async throws -> some IntentResult {
        let storage = SharedStorage.shared
        var state = storage.loadTimerState()

        guard state.phase.isActive, let endTime = state.endTime else {
            return .result()
        }

        let remaining = max(0, endTime.timeIntervalSinceNow)
        state.phase = .paused
        state.pausedRemainingSeconds = remaining
        state.endTime = nil

        storage.saveTimerState(state)
        storage.notifyWidgetReload()

        NotificationHelper.cancelPhaseEnd()

        return .result()
    }
}

struct ResumePomodoroIntent: AppIntent {
    static var title: LocalizedStringResource = "继续番茄钟"
    static var description: IntentDescription = "继续暂停的番茄钟"

    func perform() async throws -> some IntentResult {
        let storage = SharedStorage.shared
        var state = storage.loadTimerState()

        guard state.phase == .paused,
              let remaining = state.pausedRemainingSeconds else {
            return .result()
        }

        state.phase = .focusing
        state.endTime = Date().addingTimeInterval(remaining)
        state.pausedRemainingSeconds = nil

        storage.saveTimerState(state)
        storage.notifyWidgetReload()

        NotificationHelper.schedulePhaseEnd(phase: .focusing, after: remaining)

        return .result()
    }
}

struct SkipPhaseIntent: AppIntent {
    static var title: LocalizedStringResource = "跳过当前阶段"
    static var description: IntentDescription = "跳过当前番茄钟阶段"

    func perform() async throws -> some IntentResult {
        let storage = SharedStorage.shared
        let settings = storage.loadSettings()
        var state = storage.loadTimerState()

        if state.phase == .focusing {
            // 完成专注，记录 session
            if let subjectId = state.currentSubjectId,
               let startTime = state.startTime {
                let session = PomodoroSession(
                    subjectId: subjectId,
                    startTime: startTime,
                    endTime: Date(),
                    plannedDuration: TimeInterval(settings.focusMinutes * 60),
                    actualDuration: Date().timeIntervalSince(startTime),
                    isCompleted: true
                )
                storage.appendSession(session)
                state.completedPomodoros += 1
                state.sessionPomodoroCount += 1
            }

            // 进入休息
            let isLong = state.sessionPomodoroCount % settings.pomodorosPerLongBreak == 0
            let breakDuration = TimeInterval((isLong ? settings.longBreakMinutes : settings.shortBreakMinutes) * 60)
            let now = Date()

            state.phase = isLong ? .longBreak : .shortBreak
            state.startTime = now
            state.endTime = now.addingTimeInterval(breakDuration)

            NotificationHelper.schedulePhaseEnd(phase: state.phase, after: breakDuration)

        } else if state.phase.isBreak {
            // 跳过休息
            state.phase = .idle
            state.startTime = nil
            state.endTime = nil

            NotificationHelper.cancelPhaseEnd()
        }

        storage.saveTimerState(state)
        storage.notifyWidgetReload()

        return .result()
    }
}

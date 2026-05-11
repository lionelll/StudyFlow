// TimerState.swift
// Target: StudyFlowShared
// 当前计时状态，Widget 实时读取

import Foundation

enum PomodoroPhase: String, Codable {
    case idle
    case focusing
    case shortBreak
    case longBreak
    case paused

    var displayName: String {
        switch self {
        case .idle: return "待开始"
        case .focusing: return "专注中"
        case .shortBreak: return "短休息"
        case .longBreak: return "长休息"
        case .paused: return "已暂停"
        }
    }

    var isBreak: Bool {
        self == .shortBreak || self == .longBreak
    }

    var isActive: Bool {
        self == .focusing || self == .shortBreak || self == .longBreak
    }
}

struct TimerState: Codable {
    var phase: PomodoroPhase
    var currentSubjectId: UUID?
    var startTime: Date?
    var endTime: Date?
    var completedPomodoros: Int
    var pausedRemainingSeconds: TimeInterval?
    var sessionPomodoroCount: Int // 当前连续会话的番茄数（用于判断长休息）

    static var idle: TimerState {
        TimerState(
            phase: .idle,
            currentSubjectId: nil,
            startTime: nil,
            endTime: nil,
            completedPomodoros: 0,
            pausedRemainingSeconds: nil,
            sessionPomodoroCount: 0
        )
    }

    var remainingSeconds: TimeInterval? {
        guard let endTime = endTime else { return pausedRemainingSeconds }
        if phase == .paused { return pausedRemainingSeconds }
        return max(0, endTime.timeIntervalSinceNow)
    }
}

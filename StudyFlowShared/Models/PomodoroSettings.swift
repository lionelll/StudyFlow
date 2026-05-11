// PomodoroSettings.swift
// Target: StudyFlowShared
// 番茄钟配置

import Foundation

struct PomodoroSettings: Codable {
    var focusMinutes: Int = AppConstants.defaultFocusMinutes
    var shortBreakMinutes: Int = AppConstants.defaultShortBreakMinutes
    var longBreakMinutes: Int = AppConstants.defaultLongBreakMinutes
    var pomodorosPerLongBreak: Int = AppConstants.defaultPomodorosPerLongBreak
    var dailyGoal: Int = AppConstants.defaultDailyGoal
    var autoStartBreak: Bool = true
    var autoStartNextPomodoro: Bool = false
    var soundEnabled: Bool = true
    var dailyReminderEnabled: Bool = false
    var dailyReminderHour: Int = 9
    var dailyReminderMinute: Int = 0
}

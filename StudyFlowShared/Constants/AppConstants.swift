// AppConstants.swift
// Target: StudyFlowShared
// 全局常量定义

import Foundation

enum AppConstants {
    static let appGroupID = "group.com.lionel.studyflow"
    static let widgetKind = "StudyFlowWidget"

    // 文件名
    static let subjectsFile = "subjects.json"
    static let sessionsFile = "sessions.json"
    static let timerFile = "timer.json"
    static let settingsFile = "settings.json"

    // 通知 ID
    static let dailyReminderID = "daily-reminder"
    static let pomodoroEndID = "pomodoro-end"
    static let breakEndID = "break-end"
    static let goalReachedID = "goal-reached"
    static let streakWarningID = "streak-warning"

    // 默认值
    static let defaultFocusMinutes = 25
    static let defaultShortBreakMinutes = 5
    static let defaultLongBreakMinutes = 15
    static let defaultPomodorosPerLongBreak = 4
    static let defaultDailyGoal = 8
}

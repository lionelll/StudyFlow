// StudyEntry.swift
// Target: StudyFlowWidget
// Timeline Entry 数据结构

import WidgetKit

struct StudyEntry: TimelineEntry {
    let date: Date
    let timerState: TimerState
    let currentSubject: Subject?
    let todayStats: DailyStats
    let weekStats: [DailyStats]
    let allSubjects: [Subject]

    static var placeholder: StudyEntry {
        StudyEntry(
            date: Date(),
            timerState: .idle,
            currentSubject: Subject(name: "英语", iconSymbol: "book.fill", colorHex: "#4A90E2"),
            todayStats: DailyStats(
                date: Date(),
                totalPomodoros: 6,
                totalFocusMinutes: 150,
                subjectBreakdown: [:],
                currentStreak: 7
            ),
            weekStats: [],
            allSubjects: []
        )
    }
}

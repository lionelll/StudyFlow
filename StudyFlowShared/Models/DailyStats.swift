// DailyStats.swift
// Target: StudyFlowShared
// 每日统计聚合数据

import Foundation

struct DailyStats: Codable, Identifiable {
    var id: Date { date }
    let date: Date
    var totalPomodoros: Int
    var totalFocusMinutes: Int
    var subjectBreakdown: [UUID: Int]
    var currentStreak: Int

    static var empty: DailyStats {
        DailyStats(
            date: Calendar.current.startOfDay(for: Date()),
            totalPomodoros: 0,
            totalFocusMinutes: 0,
            subjectBreakdown: [:],
            currentStreak: 0
        )
    }
}

// StatsViewModel.swift
// Target: StudyFlow
// 统计数据 ViewModel

import SwiftUI

@MainActor
final class StatsViewModel: ObservableObject {
    @Published var todayStats: DailyStats = .empty
    @Published var weeklyStats: [DailyStats] = []

    private let storage = SharedStorage.shared

    init() {
        refresh()
    }

    func refresh() {
        todayStats = storage.todayStats()
        weeklyStats = storage.weekStats()
    }
}

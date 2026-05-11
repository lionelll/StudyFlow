// TodayView.swift
// Target: StudyFlow
// 今日页 - 番茄钟卡片 + 今日进度 + 科目分布

import SwiftUI

struct TodayView: View {
    @EnvironmentObject var timerVM: TimerViewModel
    @EnvironmentObject var subjectsVM: SubjectsViewModel
    @EnvironmentObject var statsVM: StatsViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 番茄钟卡片
                TimerCardView()

                // 今日统计
                todayStatsCard

                // 科目分布
                if !statsVM.todayStats.subjectBreakdown.isEmpty {
                    subjectBreakdownCard
                }
            }
            .padding(24)
        }
        .navigationTitle("今日")
        .onAppear { statsVM.refresh() }
    }

    private var todayStatsCard: some View {
        HStack(spacing: 32) {
            statItem(
                title: "已完成",
                value: "\(statsVM.todayStats.totalPomodoros)",
                subtitle: "/ \(SharedStorage.shared.loadSettings().dailyGoal) 个番茄",
                icon: "checkmark.circle.fill",
                color: .green
            )

            statItem(
                title: "专注时长",
                value: "\(statsVM.todayStats.totalFocusMinutes)",
                subtitle: "分钟",
                icon: "clock.fill",
                color: .blue
            )

            statItem(
                title: "连续天数",
                value: "\(statsVM.todayStats.currentStreak)",
                subtitle: "天",
                icon: "flame.fill",
                color: .orange
            )
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func statItem(title: String, value: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var subjectBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日科目分布")
                .font(.headline)

            ForEach(Array(statsVM.todayStats.subjectBreakdown.sorted(by: { $0.value > $1.value })), id: \.key) { subjectId, count in
                if let subject = subjectsVM.subject(for: subjectId) {
                    HStack {
                        Image(systemName: subject.iconSymbol)
                            .foregroundStyle(subject.color)
                            .frame(width: 24)
                        Text(subject.name)
                            .frame(width: 80, alignment: .leading)

                        let goal = subject.dailyPomodoroGoal
                        let progress = min(Double(count) / max(Double(goal), 1), 1.0)
                        ProgressView(value: progress)
                            .tint(subject.color)

                        Text("\(count) 🍅")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(width: 40, alignment: .trailing)
                    }
                }
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

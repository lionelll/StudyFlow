// SmallWidgetView.swift
// Target: StudyFlowWidget
// 小尺寸 Widget - 今日总览

import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: StudyEntry

    private var settings: PomodoroSettings {
        SharedStorage.shared.loadSettings()
    }

    var body: some View {
        VStack(spacing: 8) {
            // 标题
            HStack {
                Image(systemName: "book.fill")
                    .foregroundStyle(Color(hex: "#E54B4B"))
                Text("StudyFlow")
                    .font(.caption.weight(.semibold))
                Spacer()
            }

            Spacer()

            // 番茄数
            if entry.timerState.phase.isActive {
                // 计时中显示倒计时
                VStack(spacing: 4) {
                    Text(entry.timerState.phase.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    if let start = entry.timerState.startTime, let end = entry.timerState.endTime {
                        Text(timerInterval: start...end, countsDown: true)
                            .font(.system(size: 28, weight: .medium, design: .rounded))
                            .monospacedDigit()
                    }
                }
            } else {
                Text("\(entry.todayStats.totalPomodoros)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#E54B4B"))

                // 进度条
                let goal = settings.dailyGoal
                let progress = min(Double(entry.todayStats.totalPomodoros) / max(Double(goal), 1), 1.0)
                ProgressView(value: progress)
                    .tint(Color(hex: "#E54B4B"))

                Text("目标 \(goal) 个")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // 连续天数
            if entry.todayStats.currentStreak > 0 {
                HStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("\(entry.todayStats.currentStreak) 天连续")
                }
                .font(.caption2)
            }
        }
    }
}

// MediumWidgetView.swift
// Target: StudyFlowWidget
// 中尺寸 Widget - 当前番茄钟 + 今日分布

import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: StudyEntry

    private var settings: PomodoroSettings {
        SharedStorage.shared.loadSettings()
    }

    var body: some View {
        VStack(spacing: 8) {
            // 顶部状态
            HStack {
                if entry.timerState.phase.isActive || entry.timerState.phase == .paused {
                    // 计时中
                    Circle()
                        .fill(phaseColor)
                        .frame(width: 8, height: 8)
                    Text(entry.timerState.phase.displayName)
                        .font(.subheadline.weight(.medium))

                    if let subject = entry.currentSubject {
                        Text(subject.name)
                            .font(.subheadline)
                            .foregroundStyle(subject.color)
                    }

                    Spacer()

                    if let start = entry.timerState.startTime, let end = entry.timerState.endTime {
                        Text(timerInterval: start...end, countsDown: true)
                            .font(.system(.title3, design: .rounded, weight: .medium))
                            .monospacedDigit()
                    } else if let remaining = entry.timerState.pausedRemainingSeconds {
                        let mins = Int(remaining) / 60
                        let secs = Int(remaining) % 60
                        Text(String(format: "%02d:%02d", mins, secs))
                            .font(.system(.title3, design: .rounded, weight: .medium))
                            .monospacedDigit()
                    }
                } else {
                    Image(systemName: "book.fill")
                        .foregroundStyle(Color(hex: "#E54B4B"))
                    Text("StudyFlow")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                }
            }

            Divider()

            // 中部：今日统计
            HStack {
                let goal = settings.dailyGoal
                Label("\(entry.todayStats.totalPomodoros)/\(goal) 🍅", systemImage: "checkmark.circle.fill")
                    .font(.caption)

                Spacer()

                if entry.todayStats.currentStreak > 0 {
                    Label("连续 \(entry.todayStats.currentStreak) 天", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }

            // 科目分布
            if !entry.todayStats.subjectBreakdown.isEmpty {
                HStack(spacing: 12) {
                    ForEach(Array(entry.todayStats.subjectBreakdown.sorted(by: { $0.value > $1.value }).prefix(4)), id: \.key) { subjectId, count in
                        if let subject = entry.allSubjects.first(where: { $0.id == subjectId }) {
                            HStack(spacing: 2) {
                                Image(systemName: subject.iconSymbol)
                                    .font(.caption2)
                                    .foregroundStyle(subject.color)
                                Text("\(subject.name) \(count)")
                                    .font(.caption2)
                            }
                        }
                    }
                    Spacer()
                }
            }

            // 控制按钮
            HStack(spacing: 8) {
                Spacer()
                switch entry.timerState.phase {
                case .idle:
                    Button(intent: StartPomodoroIntent()) {
                        Label("开始", systemImage: "play.fill")
                            .font(.caption)
                    }
                    .tint(Color(hex: "#E54B4B"))

                case .focusing:
                    Button(intent: PausePomodoroIntent()) {
                        Label("暂停", systemImage: "pause.fill")
                            .font(.caption)
                    }
                    Button(intent: SkipPhaseIntent()) {
                        Label("跳过", systemImage: "forward.fill")
                            .font(.caption)
                    }

                case .paused:
                    Button(intent: ResumePomodoroIntent()) {
                        Label("继续", systemImage: "play.fill")
                            .font(.caption)
                    }
                    .tint(.orange)

                case .shortBreak, .longBreak:
                    Button(intent: SkipPhaseIntent()) {
                        Label("跳过休息", systemImage: "forward.fill")
                            .font(.caption)
                    }
                }
            }
        }
    }

    private var phaseColor: Color {
        switch entry.timerState.phase {
        case .focusing: return Color(hex: "#E54B4B")
        case .shortBreak, .longBreak: return Color(hex: "#5DBB63")
        case .paused: return .orange
        default: return .gray
        }
    }
}

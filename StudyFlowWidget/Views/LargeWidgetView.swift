// LargeWidgetView.swift
// Target: StudyFlowWidget
// 大尺寸 Widget - 完整面板

import SwiftUI
import WidgetKit

struct LargeWidgetView: View {
    let entry: StudyEntry

    private var settings: PomodoroSettings {
        SharedStorage.shared.loadSettings()
    }

    var body: some View {
        VStack(spacing: 10) {
            // 顶部：计时状态
            timerHeader

            Divider()

            // 本周热力条
            weekSection

            Divider()

            // 今日科目分布
            subjectSection

            Spacer(minLength: 0)

            // 控制按钮
            controlButtons
        }
    }

    // MARK: - 子视图

    private var timerHeader: some View {
        HStack {
            if entry.timerState.phase.isActive || entry.timerState.phase == .paused {
                Circle()
                    .fill(phaseColor)
                    .frame(width: 8, height: 8)
                Text(entry.timerState.phase.displayName)
                    .font(.subheadline.weight(.medium))

                if let subject = entry.currentSubject {
                    Text("·")
                        .foregroundStyle(.secondary)
                    Text(subject.name)
                        .font(.subheadline)
                        .foregroundStyle(subject.color)
                }

                Spacer()

                if let start = entry.timerState.startTime, let end = entry.timerState.endTime {
                    Text(timerInterval: start...end, countsDown: true)
                        .font(.system(.title2, design: .rounded, weight: .medium))
                        .monospacedDigit()
                } else if let remaining = entry.timerState.pausedRemainingSeconds {
                    let mins = Int(remaining) / 60
                    let secs = Int(remaining) % 60
                    Text(String(format: "%02d:%02d", mins, secs))
                        .font(.system(.title2, design: .rounded, weight: .medium))
                        .monospacedDigit()
                }
            } else {
                Image(systemName: "book.fill")
                    .foregroundStyle(Color(hex: "#E54B4B"))
                Text("StudyFlow")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(entry.todayStats.totalPomodoros)/\(settings.dailyGoal) 🍅")
                    .font(.subheadline)

                if entry.todayStats.currentStreak > 0 {
                    Label("\(entry.todayStats.currentStreak)天", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
        }
    }

    private var weekSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("本周")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            HStack(spacing: 6) {
                let weekdays = ["一", "二", "三", "四", "五", "六", "日"]
                ForEach(Array(entry.weekStats.enumerated()), id: \.offset) { index, stat in
                    VStack(spacing: 4) {
                        // 条形
                        let maxPomodoros = max(entry.weekStats.map(\.totalPomodoros).max() ?? 1, 1)
                        let height = CGFloat(stat.totalPomodoros) / CGFloat(maxPomodoros) * 40
                        RoundedRectangle(cornerRadius: 2)
                            .fill(stat.totalPomodoros > 0 ? Color(hex: "#E54B4B").opacity(0.7) : Color.gray.opacity(0.15))
                            .frame(width: 16, height: max(height, 4))
                            .frame(height: 40, alignment: .bottom)

                        Text("\(stat.totalPomodoros)")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)

                        Text(index < weekdays.count ? weekdays[index] : "")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                    if index < entry.weekStats.count - 1 {
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }

    private var subjectSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("今日科目分布")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            if entry.todayStats.subjectBreakdown.isEmpty {
                Text("今天还没有学习记录")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(Array(entry.todayStats.subjectBreakdown.sorted(by: { $0.value > $1.value }).prefix(4)), id: \.key) { subjectId, count in
                    if let subject = entry.allSubjects.first(where: { $0.id == subjectId }) {
                        SubjectRow(subject: subject, count: count, maxCount: entry.todayStats.subjectBreakdown.values.max() ?? 1)
                    }
                }
            }
        }
    }

    private var controlButtons: some View {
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

    private var phaseColor: Color {
        switch entry.timerState.phase {
        case .focusing: return Color(hex: "#E54B4B")
        case .shortBreak, .longBreak: return Color(hex: "#5DBB63")
        case .paused: return .orange
        default: return .gray
        }
    }
}

// TimerCardView.swift
// Target: StudyFlow
// 番茄钟卡片 - 圆环倒计时、控制按钮

import SwiftUI

struct TimerCardView: View {
    @EnvironmentObject var timerVM: TimerViewModel
    @EnvironmentObject var subjectsVM: SubjectsViewModel

    var body: some View {
        VStack(spacing: 20) {
            // 状态标签
            HStack {
                Circle()
                    .fill(phaseColor)
                    .frame(width: 8, height: 8)
                Text(timerVM.timerState.phase.displayName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)

                if let subject = timerVM.currentSubject {
                    Text("·")
                        .foregroundStyle(.secondary)
                    Label(subject.name, systemImage: subject.iconSymbol)
                        .font(.subheadline)
                        .foregroundStyle(subject.color)
                }
            }

            // 圆环计时器
            ZStack {
                Circle()
                    .stroke(lineWidth: 8)
                    .foregroundStyle(.quaternary)

                Circle()
                    .trim(from: 0, to: timerVM.progress)
                    .stroke(phaseColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: timerVM.progress)

                VStack(spacing: 4) {
                    Text(timerVM.timeString)
                        .font(.system(size: 48, weight: .light, design: .rounded))
                        .monospacedDigit()

                    if timerVM.timerState.phase != .idle {
                        Text("第 \(timerVM.timerState.sessionPomodoroCount + 1) 个番茄")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 200, height: 200)

            // 科目选择（仅空闲时）
            if timerVM.timerState.phase == .idle {
                subjectPicker
            }

            // 控制按钮
            controlButtons
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private var phaseColor: Color {
        switch timerVM.timerState.phase {
        case .idle: return .gray
        case .focusing: return Color(hex: "#E54B4B")
        case .shortBreak, .longBreak: return Color(hex: "#5DBB63")
        case .paused: return .orange
        }
    }

    private var subjectPicker: some View {
        Menu {
            ForEach(subjectsVM.activeSubjects) { subject in
                Button {
                    timerVM.selectSubject(subject)
                } label: {
                    Label(subject.name, systemImage: subject.iconSymbol)
                }
            }
        } label: {
            HStack {
                if let subject = timerVM.currentSubject {
                    Label(subject.name, systemImage: subject.iconSymbol)
                } else {
                    Label("选择科目", systemImage: "book.closed.fill")
                }
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.quaternary, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var controlButtons: some View {
        HStack(spacing: 16) {
            switch timerVM.timerState.phase {
            case .idle:
                Button {
                    timerVM.startFocus()
                } label: {
                    Label("开始专注", systemImage: "play.fill")
                        .frame(width: 140)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(hex: "#E54B4B"))
                .disabled(timerVM.currentSubject == nil)

            case .focusing:
                Button {
                    timerVM.pause()
                } label: {
                    Label("暂停", systemImage: "pause.fill")
                        .frame(width: 100)
                }
                .buttonStyle(.bordered)

                Button {
                    timerVM.skip()
                } label: {
                    Label("跳过", systemImage: "forward.fill")
                        .frame(width: 100)
                }
                .buttonStyle(.bordered)

            case .paused:
                Button {
                    timerVM.resume()
                } label: {
                    Label("继续", systemImage: "play.fill")
                        .frame(width: 100)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                Button {
                    timerVM.stop()
                } label: {
                    Label("停止", systemImage: "stop.fill")
                        .frame(width: 100)
                }
                .buttonStyle(.bordered)
                .tint(.red)

            case .shortBreak, .longBreak:
                Button {
                    timerVM.skip()
                } label: {
                    Label("跳过休息", systemImage: "forward.fill")
                        .frame(width: 140)
                }
                .buttonStyle(.bordered)

                Button {
                    timerVM.stop()
                } label: {
                    Label("结束", systemImage: "stop.fill")
                        .frame(width: 100)
                }
                .buttonStyle(.bordered)
                .tint(.red)
            }
        }
    }
}

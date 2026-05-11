// SettingsView.swift
// Target: StudyFlow
// 设置页 - 番茄钟时长、提醒、数据管理

import SwiftUI
import WidgetKit

struct SettingsView: View {
    @State private var settings = SharedStorage.shared.loadSettings()
    @State private var showExportSuccess = false

    var body: some View {
        Form {
            Section("番茄钟时长") {
                Stepper("专注时长: \(settings.focusMinutes) 分钟", value: $settings.focusMinutes, in: 5...60, step: 5)
                Stepper("短休息: \(settings.shortBreakMinutes) 分钟", value: $settings.shortBreakMinutes, in: 1...15)
                Stepper("长休息: \(settings.longBreakMinutes) 分钟", value: $settings.longBreakMinutes, in: 5...30, step: 5)
                Stepper("每 \(settings.pomodorosPerLongBreak) 个番茄后长休息", value: $settings.pomodorosPerLongBreak, in: 2...8)
            }

            Section("每日目标") {
                Stepper("每日目标: \(settings.dailyGoal) 个番茄", value: $settings.dailyGoal, in: 1...20)
            }

            Section("自动化") {
                Toggle("番茄完成后自动开始休息", isOn: $settings.autoStartBreak)
                Toggle("休息后自动开始下一个番茄", isOn: $settings.autoStartNextPomodoro)
                Toggle("声音提醒", isOn: $settings.soundEnabled)
            }

            Section("每日学习提醒") {
                Toggle("启用每日提醒", isOn: $settings.dailyReminderEnabled)
                if settings.dailyReminderEnabled {
                    HStack {
                        Text("提醒时间")
                        Spacer()
                        Picker("小时", selection: $settings.dailyReminderHour) {
                            ForEach(0..<24, id: \.self) { Text("\($0)时") }
                        }
                        .frame(width: 80)
                        Picker("分钟", selection: $settings.dailyReminderMinute) {
                            ForEach([0, 15, 30, 45], id: \.self) { Text("\($0)分") }
                        }
                        .frame(width: 80)
                    }
                }
            }

            Section("数据管理") {
                Button("导出数据 (JSON)") {
                    exportData()
                }

                Button("调试: 刷新 Widget") {
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("设置")
        .onChange(of: settings) { _, newValue in
            SharedStorage.shared.saveSettings(newValue)
            if newValue.dailyReminderEnabled {
                NotificationService.shared.scheduleDailyReminder(
                    hour: newValue.dailyReminderHour,
                    minute: newValue.dailyReminderMinute
                )
            } else {
                NotificationService.shared.cancelDailyReminder()
            }
        }
        .alert("导出成功", isPresented: $showExportSuccess) {
            Button("好的") {}
        } message: {
            Text("数据已保存到桌面")
        }
    }

    private func exportData() {
        let subjects = SharedStorage.shared.loadSubjects()
        let sessions = SharedStorage.shared.loadAllSessions()

        struct ExportData: Encodable {
            let subjects: [Subject]
            let sessions: [PomodoroSession]
            let exportDate: Date
        }

        let data = ExportData(subjects: subjects, sessions: sessions, exportDate: Date())
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted

        guard let json = try? encoder.encode(data) else { return }

        let desktopURL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop")
            .appendingPathComponent("StudyFlow-Export-\(Date().formatted(.dateTime.year().month().day())).json")

        try? json.write(to: desktopURL)
        showExportSuccess = true
    }
}

extension PomodoroSettings: Equatable {
    public static func == (lhs: PomodoroSettings, rhs: PomodoroSettings) -> Bool {
        lhs.focusMinutes == rhs.focusMinutes &&
        lhs.shortBreakMinutes == rhs.shortBreakMinutes &&
        lhs.longBreakMinutes == rhs.longBreakMinutes &&
        lhs.pomodorosPerLongBreak == rhs.pomodorosPerLongBreak &&
        lhs.dailyGoal == rhs.dailyGoal &&
        lhs.autoStartBreak == rhs.autoStartBreak &&
        lhs.autoStartNextPomodoro == rhs.autoStartNextPomodoro &&
        lhs.soundEnabled == rhs.soundEnabled &&
        lhs.dailyReminderEnabled == rhs.dailyReminderEnabled &&
        lhs.dailyReminderHour == rhs.dailyReminderHour &&
        lhs.dailyReminderMinute == rhs.dailyReminderMinute
    }
}

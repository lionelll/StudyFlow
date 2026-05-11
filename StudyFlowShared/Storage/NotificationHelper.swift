// NotificationHelper.swift
// Target: StudyFlowShared
// 通知辅助工具，供 Widget Intent 和主 App 共用

import Foundation
import UserNotifications

enum NotificationHelper {
    static func schedulePhaseEnd(phase: PomodoroPhase, after seconds: TimeInterval) {
        let center = UNUserNotificationCenter.current()
        cancelPhaseEnd()

        let content = UNMutableNotificationContent()

        switch phase {
        case .focusing:
            content.title = "🍅 专注完成！"
            content.body = "该休息一下啦"
        case .shortBreak:
            content.title = "⏰ 休息结束"
            content.body = "准备好开始下一个番茄钟了吗？"
        case .longBreak:
            content.title = "☕️ 长休息结束"
            content.body = "充电完毕，继续冲！"
        default:
            return
        }

        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        let request = UNNotificationRequest(
            identifier: AppConstants.pomodoroEndID,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    static func cancelPhaseEnd() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: [AppConstants.pomodoroEndID, AppConstants.breakEndID]
        )
    }
}

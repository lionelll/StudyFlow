// NotificationService.swift
// Target: StudyFlow
// 本地通知管理

import Foundation
import UserNotifications

final class NotificationService: @unchecked Sendable {
    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()

    private init() {}

    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error {
                print("通知权限请求失败: \(error)")
            }
        }
    }

    // MARK: - 番茄钟阶段切换通知

    func schedulePhaseEnd(phase: PomodoroPhase, after seconds: TimeInterval) {
        cancelPhaseEnd()

        let content = UNMutableNotificationContent()

        switch phase {
        case .focusing:
            content.title = "🍅 专注完成！"
            content.body = "该休息一下啦"
            content.categoryIdentifier = "FOCUS_END"
        case .shortBreak:
            content.title = "⏰ 休息结束"
            content.body = "准备好开始下一个番茄钟了吗？"
            content.categoryIdentifier = "BREAK_END"
        case .longBreak:
            content.title = "☕️ 长休息结束"
            content.body = "充电完毕，继续冲！"
            content.categoryIdentifier = "BREAK_END"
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

    func cancelPhaseEnd() {
        center.removePendingNotificationRequests(withIdentifiers: [
            AppConstants.pomodoroEndID,
            AppConstants.breakEndID
        ])
    }

    // MARK: - 每日提醒

    func scheduleDailyReminder(hour: Int, minute: Int) {
        cancelDailyReminder()

        let content = UNMutableNotificationContent()
        content.title = "📚 学习时间到"
        content.body = "今天还没开始学习哦，来一个番茄钟吧！"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: AppConstants.dailyReminderID,
            content: content,
            trigger: trigger
        )

        center.add(request)
    }

    func cancelDailyReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [AppConstants.dailyReminderID])
    }

    // MARK: - 目标达成

    func notifyGoalReached(streak: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🎉 今日目标达成！"
        content.body = streak > 1 ? "太棒了！已连续学习 \(streak) 天" : "太棒了！继续保持"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: AppConstants.goalReachedID,
            content: content,
            trigger: nil // 立即触发
        )

        center.add(request)
    }

    // MARK: - 取消所有

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}

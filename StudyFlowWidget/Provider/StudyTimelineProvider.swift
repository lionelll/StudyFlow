// StudyTimelineProvider.swift
// Target: StudyFlowWidget
// Timeline 数据提供者

import WidgetKit

struct StudyTimelineProvider: TimelineProvider {
    private let storage = SharedStorage.shared

    func placeholder(in context: Context) -> StudyEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (StudyEntry) -> Void) {
        completion(createEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StudyEntry>) -> Void) {
        let now = Date()
        let timerState = storage.loadTimerState()

        var entries: [StudyEntry] = []

        if timerState.phase.isActive, let endTime = timerState.endTime {
            // 计时中：每分钟生成一个 entry
            var entryDate = now
            while entryDate <= endTime {
                entries.append(createEntry(date: entryDate))
                entryDate = entryDate.addingTimeInterval(60)
            }
            // endTime 后再加一个
            entries.append(createEntry(date: endTime.addingTimeInterval(1)))

            let timeline = Timeline(entries: entries, policy: .atEnd)
            completion(timeline)
        } else {
            // 空闲或暂停：单个 entry，等待主 App 刷新
            entries.append(createEntry(date: now))

            // 在午夜刷新（更新连续天数和今日统计）
            let calendar = Calendar.current
            let tomorrow = calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: now)!)
            let timeline = Timeline(entries: entries, policy: .after(tomorrow))
            completion(timeline)
        }
    }

    private func createEntry(date: Date) -> StudyEntry {
        let timerState = storage.loadTimerState()
        let subjects = storage.loadSubjects()
        let currentSubject: Subject? = timerState.currentSubjectId.flatMap { id in
            subjects.first { $0.id == id }
        }

        return StudyEntry(
            date: date,
            timerState: timerState,
            currentSubject: currentSubject,
            todayStats: storage.todayStats(),
            weekStats: storage.weekStats(),
            allSubjects: subjects
        )
    }
}

// SharedStorage.swift
// Target: StudyFlowShared
// 统一数据存储接口，主 App 和 Widget 共享

import Foundation
import WidgetKit

final class SharedStorage: @unchecked Sendable {
    static let shared = SharedStorage()

    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private var containerURL: URL? {
        fileManager.containerURL(forSecurityApplicationGroupIdentifier: AppConstants.appGroupID)
    }

    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    // MARK: - Private Helpers

    private func fileURL(for filename: String) -> URL? {
        containerURL?.appendingPathComponent(filename)
    }

    private func load<T: Decodable>(_ type: T.Type, from filename: String) -> T? {
        guard let url = fileURL(for: filename),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private func save<T: Encodable>(_ value: T, to filename: String) {
        guard let url = fileURL(for: filename),
              let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }

    // MARK: - Subjects

    func loadSubjects() -> [Subject] {
        load([Subject].self, from: AppConstants.subjectsFile) ?? []
    }

    func saveSubjects(_ subjects: [Subject]) {
        save(subjects, to: AppConstants.subjectsFile)
    }

    func addSubject(_ subject: Subject) {
        var subjects = loadSubjects()
        subjects.append(subject)
        saveSubjects(subjects)
    }

    func updateSubject(_ subject: Subject) {
        var subjects = loadSubjects()
        if let index = subjects.firstIndex(where: { $0.id == subject.id }) {
            subjects[index] = subject
            saveSubjects(subjects)
        }
    }

    func deleteSubject(id: UUID) {
        var subjects = loadSubjects()
        subjects.removeAll { $0.id == id }
        saveSubjects(subjects)
    }

    func subject(for id: UUID) -> Subject? {
        loadSubjects().first { $0.id == id }
    }

    // MARK: - Sessions

    func loadAllSessions() -> [PomodoroSession] {
        load([PomodoroSession].self, from: AppConstants.sessionsFile) ?? []
    }

    func saveAllSessions(_ sessions: [PomodoroSession]) {
        save(sessions, to: AppConstants.sessionsFile)
    }

    func loadSessions(from startDate: Date, to endDate: Date) -> [PomodoroSession] {
        loadAllSessions().filter { $0.startTime >= startDate && $0.startTime <= endDate }
    }

    func appendSession(_ session: PomodoroSession) {
        var sessions = loadAllSessions()
        sessions.append(session)
        saveAllSessions(sessions)
    }

    func sessionsToday() -> [PomodoroSession] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        return loadSessions(from: start, to: end)
    }

    func sessionsOn(date: Date) -> [PomodoroSession] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        return loadSessions(from: start, to: end)
    }

    func sessionsThisWeek() -> [PomodoroSession] {
        let calendar = Calendar.current
        let now = Date()
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start else {
            return []
        }
        return loadSessions(from: weekStart, to: now)
    }

    // MARK: - Timer State

    func loadTimerState() -> TimerState {
        load(TimerState.self, from: AppConstants.timerFile) ?? .idle
    }

    func saveTimerState(_ state: TimerState) {
        save(state, to: AppConstants.timerFile)
    }

    // MARK: - Settings

    func loadSettings() -> PomodoroSettings {
        load(PomodoroSettings.self, from: AppConstants.settingsFile) ?? PomodoroSettings()
    }

    func saveSettings(_ settings: PomodoroSettings) {
        save(settings, to: AppConstants.settingsFile)
    }

    // MARK: - Stats

    func todayStats() -> DailyStats {
        let sessions = sessionsToday()
        let completed = sessions.filter { $0.isCompleted }
        let calendar = Calendar.current

        var breakdown: [UUID: Int] = [:]
        for session in completed {
            breakdown[session.subjectId, default: 0] += 1
        }

        return DailyStats(
            date: calendar.startOfDay(for: Date()),
            totalPomodoros: completed.count,
            totalFocusMinutes: Int(completed.reduce(0) { $0 + $1.actualDuration } / 60),
            subjectBreakdown: breakdown,
            currentStreak: computeStreak()
        )
    }

    func statsForDate(_ date: Date) -> DailyStats {
        let sessions = sessionsOn(date: date)
        let completed = sessions.filter { $0.isCompleted }
        let calendar = Calendar.current

        var breakdown: [UUID: Int] = [:]
        for session in completed {
            breakdown[session.subjectId, default: 0] += 1
        }

        return DailyStats(
            date: calendar.startOfDay(for: date),
            totalPomodoros: completed.count,
            totalFocusMinutes: Int(completed.reduce(0) { $0 + $1.actualDuration } / 60),
            subjectBreakdown: breakdown,
            currentStreak: 0
        )
    }

    func weekStats() -> [DailyStats] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return statsForDate(date)
        }.reversed()
    }

    func computeStreak() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var streak = 0
        var date = today

        while true {
            let hasStudy = !sessionsOn(date: date).filter({ $0.isCompleted }).isEmpty
            if hasStudy {
                streak += 1
                date = calendar.date(byAdding: .day, value: -1, to: date)!
            } else {
                if calendar.isDateInToday(date) {
                    date = calendar.date(byAdding: .day, value: -1, to: date)!
                    continue
                }
                break
            }
        }
        return streak
    }

    // MARK: - Widget 刷新

    func notifyWidgetReload() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}

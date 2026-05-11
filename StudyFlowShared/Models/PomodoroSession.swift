// PomodoroSession.swift
// Target: StudyFlowShared
// 番茄钟会话记录

import Foundation

struct PomodoroSession: Codable, Identifiable {
    let id: UUID
    let subjectId: UUID
    let startTime: Date
    let endTime: Date
    let plannedDuration: TimeInterval
    let actualDuration: TimeInterval
    let isCompleted: Bool
    var note: String?

    init(
        id: UUID = UUID(),
        subjectId: UUID,
        startTime: Date,
        endTime: Date = Date(),
        plannedDuration: TimeInterval,
        actualDuration: TimeInterval,
        isCompleted: Bool,
        note: String? = nil
    ) {
        self.id = id
        self.subjectId = subjectId
        self.startTime = startTime
        self.endTime = endTime
        self.plannedDuration = plannedDuration
        self.actualDuration = actualDuration
        self.isCompleted = isCompleted
        self.note = note
    }
}

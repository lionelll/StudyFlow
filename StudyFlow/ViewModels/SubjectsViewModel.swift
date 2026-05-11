// SubjectsViewModel.swift
// Target: StudyFlow
// 科目管理 ViewModel

import SwiftUI

@MainActor
final class SubjectsViewModel: ObservableObject {
    @Published var subjects: [Subject] = []

    private let storage = SharedStorage.shared

    var activeSubjects: [Subject] {
        subjects.filter { !$0.isArchived }
    }

    var archivedSubjects: [Subject] {
        subjects.filter { $0.isArchived }
    }

    init() {
        subjects = storage.loadSubjects()
    }

    func add(_ subject: Subject) {
        storage.addSubject(subject)
        subjects = storage.loadSubjects()
    }

    func update(_ subject: Subject) {
        storage.updateSubject(subject)
        subjects = storage.loadSubjects()
    }

    func delete(_ subject: Subject) {
        storage.deleteSubject(id: subject.id)
        subjects = storage.loadSubjects()
    }

    func subject(for id: UUID) -> Subject? {
        subjects.first { $0.id == id }
    }

    func refresh() {
        subjects = storage.loadSubjects()
    }
}

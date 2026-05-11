// SubjectListView.swift
// Target: StudyFlow
// 科目管理列表

import SwiftUI

struct SubjectListView: View {
    @EnvironmentObject var subjectsVM: SubjectsViewModel
    @State private var showingEditor = false
    @State private var editingSubject: Subject?

    var body: some View {
        VStack {
            if subjectsVM.subjects.isEmpty {
                ContentUnavailableView {
                    Label("还没有科目", systemImage: "books.vertical")
                } description: {
                    Text("添加你正在学习的科目吧")
                } actions: {
                    Button("添加科目") { showingEditor = true }
                        .buttonStyle(.borderedProminent)
                }
            } else {
                List {
                    Section("活跃科目") {
                        ForEach(subjectsVM.activeSubjects) { subject in
                            subjectRow(subject)
                        }
                    }

                    if !subjectsVM.archivedSubjects.isEmpty {
                        Section("已归档") {
                            ForEach(subjectsVM.archivedSubjects) { subject in
                                subjectRow(subject)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("科目管理")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editingSubject = nil
                    showingEditor = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingEditor) {
            SubjectEditorView(subject: editingSubject) { subject in
                if editingSubject != nil {
                    subjectsVM.update(subject)
                } else {
                    subjectsVM.add(subject)
                }
            }
        }
    }

    private func subjectRow(_ subject: Subject) -> some View {
        HStack(spacing: 12) {
            Image(systemName: subject.iconSymbol)
                .font(.title3)
                .foregroundStyle(subject.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(subject.name)
                    .font(.body.weight(.medium))
                Text("每日目标 \(subject.dailyPomodoroGoal) 个番茄")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if subject.isArchived {
                Text("已归档")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
        .contextMenu {
            Button("编辑") {
                editingSubject = subject
                showingEditor = true
            }

            Button(subject.isArchived ? "取消归档" : "归档") {
                var updated = subject
                updated.isArchived.toggle()
                subjectsVM.update(updated)
            }

            Divider()

            Button("删除", role: .destructive) {
                subjectsVM.delete(subject)
            }
        }
    }
}

// SubjectEditorView.swift
// Target: StudyFlow
// 科目添加/编辑表单

import SwiftUI

struct SubjectEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let subject: Subject?
    let onSave: (Subject) -> Void

    @State private var name: String = ""
    @State private var iconSymbol: String = "book.fill"
    @State private var colorHex: String = "#4A90E2"
    @State private var dailyGoal: Int = 4

    private let iconOptions = [
        "book.fill", "function", "chevron.left.forwardslash.chevron.right",
        "globe", "atom", "paintbrush.fill", "music.note",
        "pencil.and.ruler", "brain.head.profile", "chart.bar.fill",
        "desktopcomputer", "flask.fill"
    ]

    private let colorOptions = [
        "#4A90E2", "#E54B4B", "#7B61FF", "#5DBB63",
        "#F5A623", "#50E3C2", "#BD10E0", "#9013FE"
    ]

    var body: some View {
        VStack(spacing: 0) {
            // 标题
            HStack {
                Text(subject == nil ? "添加科目" : "编辑科目")
                    .font(.headline)
                Spacer()
                Button("取消") { dismiss() }
                    .buttonStyle(.plain)
            }
            .padding()

            Divider()

            Form {
                TextField("科目名称", text: $name)
                    .textFieldStyle(.roundedBorder)

                // 图标选择
                LabeledContent("图标") {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(36)), count: 6), spacing: 8) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button {
                                iconSymbol = icon
                            } label: {
                                Image(systemName: icon)
                                    .font(.title3)
                                    .frame(width: 32, height: 32)
                                    .background(
                                        iconSymbol == icon
                                            ? Color.accentColor.opacity(0.2)
                                            : Color.clear,
                                        in: RoundedRectangle(cornerRadius: 6)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                // 颜色选择
                LabeledContent("颜色") {
                    HStack(spacing: 8) {
                        ForEach(colorOptions, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Circle()
                                        .stroke(.primary, lineWidth: colorHex == hex ? 2 : 0)
                                )
                                .onTapGesture { colorHex = hex }
                        }
                    }
                }

                Stepper("每日目标: \(dailyGoal) 个番茄", value: $dailyGoal, in: 1...20)
            }
            .formStyle(.grouped)

            Divider()

            // 保存按钮
            HStack {
                Spacer()
                Button("保存") {
                    let result = Subject(
                        id: subject?.id ?? UUID(),
                        name: name,
                        iconSymbol: iconSymbol,
                        colorHex: colorHex,
                        dailyPomodoroGoal: dailyGoal,
                        createdAt: subject?.createdAt ?? Date(),
                        isArchived: subject?.isArchived ?? false
                    )
                    onSave(result)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()
        }
        .frame(width: 420, height: 480)
        .onAppear {
            if let subject {
                name = subject.name
                iconSymbol = subject.iconSymbol
                colorHex = subject.colorHex
                dailyGoal = subject.dailyPomodoroGoal
            }
        }
    }
}

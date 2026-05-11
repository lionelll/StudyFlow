// SubjectRow.swift
// Target: StudyFlowWidget
// Widget 科目进度行

import SwiftUI

struct SubjectRow: View {
    let subject: Subject
    let count: Int
    let maxCount: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: subject.iconSymbol)
                .font(.caption2)
                .foregroundStyle(subject.color)
                .frame(width: 14)

            Text(subject.name)
                .font(.caption2)
                .frame(width: 50, alignment: .leading)
                .lineLimit(1)

            GeometryReader { geo in
                let progress = CGFloat(count) / CGFloat(max(maxCount, 1))
                RoundedRectangle(cornerRadius: 2)
                    .fill(subject.color.opacity(0.6))
                    .frame(width: geo.size.width * progress)
            }
            .frame(height: 8)

            Text("\(count) 🍅")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .frame(width: 32, alignment: .trailing)
        }
    }
}

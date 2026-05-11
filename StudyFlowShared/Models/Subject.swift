// Subject.swift
// Target: StudyFlowShared
// 学习科目模型

import Foundation
import SwiftUI

struct Subject: Codable, Identifiable, Hashable {
    let id: UUID
    var name: String
    var iconSymbol: String
    var colorHex: String
    var dailyPomodoroGoal: Int
    var createdAt: Date
    var isArchived: Bool

    init(
        id: UUID = UUID(),
        name: String,
        iconSymbol: String = "book.fill",
        colorHex: String = "#4A90E2",
        dailyPomodoroGoal: Int = AppConstants.defaultDailyGoal / 2,
        createdAt: Date = Date(),
        isArchived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.iconSymbol = iconSymbol
        self.colorHex = colorHex
        self.dailyPomodoroGoal = dailyPomodoroGoal
        self.createdAt = createdAt
        self.isArchived = isArchived
    }

    var color: Color {
        Color(hex: colorHex)
    }
}

// MARK: - Color hex 扩展
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)

        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}

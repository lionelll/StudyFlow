// HistoryView.swift
// Target: StudyFlow
// 历史记录 - 热力图 + 日期详情 + 图表

import SwiftUI
import Charts

struct HistoryView: View {
    @EnvironmentObject var statsVM: StatsViewModel
    @State private var selectedDate: Date? = nil

    private let calendar = Calendar.current

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 热力图（最近 12 周）
                heatmapSection

                // 本周图表
                weekChartSection

                // 选中日期的详情
                if let date = selectedDate {
                    dayDetailSection(date: date)
                }
            }
            .padding(24)
        }
        .navigationTitle("历史记录")
        .onAppear { statsVM.refresh() }
    }

    // MARK: - 热力图

    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("最近 12 周")
                .font(.headline)

            let weeks = heatmapData()

            HStack(alignment: .top, spacing: 3) {
                // 星期标签
                VStack(spacing: 3) {
                    ForEach(["一", "二", "三", "四", "五", "六", "日"], id: \.self) { day in
                        Text(day)
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                            .frame(width: 16, height: 14)
                    }
                }

                ForEach(weeks.indices, id: \.self) { weekIndex in
                    VStack(spacing: 3) {
                        ForEach(weeks[weekIndex], id: \.date) { day in
                            Rectangle()
                                .fill(heatColor(count: day.count))
                                .frame(width: 14, height: 14)
                                .cornerRadius(2)
                                .onTapGesture {
                                    selectedDate = day.date
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 2)
                                        .stroke(
                                            selectedDate.map { calendar.isDate($0, inSameDayAs: day.date) } == true
                                                ? Color.accentColor : Color.clear,
                                            lineWidth: 1.5
                                        )
                                )
                        }
                    }
                }
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private struct HeatmapDay {
        let date: Date
        let count: Int
    }

    private func heatmapData() -> [[HeatmapDay]] {
        let today = calendar.startOfDay(for: Date())
        let totalDays = 84 // 12 weeks
        var weeks: [[HeatmapDay]] = []
        var currentWeek: [HeatmapDay] = []

        for i in stride(from: totalDays - 1, through: 0, by: -1) {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let sessions = SharedStorage.shared.sessionsOn(date: date).filter { $0.isCompleted }
            let day = HeatmapDay(date: date, count: sessions.count)

            let weekday = calendar.component(.weekday, from: date)
            // 转为周一=0的序列
            let mondayBased = (weekday + 5) % 7

            if mondayBased == 0 && !currentWeek.isEmpty {
                weeks.append(currentWeek)
                currentWeek = []
            }
            currentWeek.append(day)
        }
        if !currentWeek.isEmpty { weeks.append(currentWeek) }
        return weeks
    }

    private func heatColor(count: Int) -> Color {
        switch count {
        case 0: return Color.gray.opacity(0.15)
        case 1...2: return Color.green.opacity(0.3)
        case 3...5: return Color.green.opacity(0.5)
        case 6...8: return Color.green.opacity(0.7)
        default: return Color.green.opacity(0.9)
        }
    }

    // MARK: - 本周图表

    private var weekChartSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("本周番茄数")
                .font(.headline)

            Chart(statsVM.weeklyStats) { stat in
                BarMark(
                    x: .value("日期", stat.date, unit: .day),
                    y: .value("番茄数", stat.totalPomodoros)
                )
                .foregroundStyle(Color(hex: "#E54B4B").gradient)
                .cornerRadius(4)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                }
            }
            .frame(height: 160)
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - 日期详情

    private func dayDetailSection(date: Date) -> some View {
        let stats = SharedStorage.shared.statsForDate(date)
        let sessions = SharedStorage.shared.sessionsOn(date: date).filter { $0.isCompleted }

        return VStack(alignment: .leading, spacing: 12) {
            Text(date.formatted(.dateTime.month().day().weekday(.wide)))
                .font(.headline)

            HStack(spacing: 24) {
                Label("\(stats.totalPomodoros) 个番茄", systemImage: "checkmark.circle.fill")
                Label("\(stats.totalFocusMinutes) 分钟", systemImage: "clock.fill")
            }
            .foregroundStyle(.secondary)

            if sessions.isEmpty {
                Text("当天没有学习记录")
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(sessions) { session in
                    HStack {
                        if let subject = SharedStorage.shared.subject(for: session.subjectId) {
                            Image(systemName: subject.iconSymbol)
                                .foregroundStyle(subject.color)
                            Text(subject.name)
                        }
                        Spacer()
                        Text(session.startTime.formatted(.dateTime.hour().minute()))
                            .foregroundStyle(.secondary)
                        Text("\(Int(session.actualDuration / 60))min")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

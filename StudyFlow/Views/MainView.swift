// MainView.swift
// Target: StudyFlow
// 主窗口 - NavigationSplitView 侧边栏导航

import SwiftUI

enum SidebarItem: String, CaseIterable, Identifiable {
    case today = "今日"
    case history = "历史"
    case subjects = "科目"
    case settings = "设置"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .today: return "flame.fill"
        case .history: return "calendar"
        case .subjects: return "books.vertical.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct MainView: View {
    @State private var selectedItem: SidebarItem? = .today

    var body: some View {
        NavigationSplitView {
            List(SidebarItem.allCases, selection: $selectedItem) { item in
                Label(item.rawValue, systemImage: item.icon)
                    .tag(item)
            }
            .navigationSplitViewColumnWidth(min: 160, ideal: 180, max: 220)
            .listStyle(.sidebar)
        } detail: {
            switch selectedItem {
            case .today:
                TodayView()
            case .history:
                HistoryView()
            case .subjects:
                SubjectListView()
            case .settings:
                SettingsView()
            case nil:
                TodayView()
            }
        }
    }
}

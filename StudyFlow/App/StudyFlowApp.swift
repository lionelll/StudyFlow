// StudyFlowApp.swift
// Target: StudyFlow
// App 入口

import SwiftUI

@main
struct StudyFlowApp: App {
    @StateObject private var timerVM = TimerViewModel()
    @StateObject private var subjectsVM = SubjectsViewModel()
    @StateObject private var statsVM = StatsViewModel()

    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(timerVM)
                .environmentObject(subjectsVM)
                .environmentObject(statsVM)
                .onAppear {
                    NotificationService.shared.requestAuthorization()
                }
        }
        .defaultSize(width: 900, height: 640)
    }
}

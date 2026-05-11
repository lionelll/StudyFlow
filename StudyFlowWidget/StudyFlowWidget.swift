// StudyFlowWidget.swift
// Target: StudyFlowWidget
// Widget 主入口

import WidgetKit
import SwiftUI

@main
struct StudyFlowWidgetBundle: WidgetBundle {
    var body: some Widget {
        StudyFlowWidget()
    }
}

struct StudyFlowWidget: Widget {
    let kind = AppConstants.widgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StudyTimelineProvider()) { entry in
            StudyWidgetView(entry: entry)
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("StudyFlow")
        .description("追踪你的番茄钟学习进度")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

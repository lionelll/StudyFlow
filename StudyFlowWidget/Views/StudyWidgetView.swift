// StudyWidgetView.swift
// Target: StudyFlowWidget
// Widget 根视图，按 family 分发

import SwiftUI
import WidgetKit

struct StudyWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: StudyEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

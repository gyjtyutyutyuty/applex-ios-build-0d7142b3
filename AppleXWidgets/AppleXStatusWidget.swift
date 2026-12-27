import SwiftUI
import WidgetKit

struct AppleXEntry: TimelineEntry {
    let date: Date
}

struct AppleXProvider: TimelineProvider {
    func placeholder(in context: Context) -> AppleXEntry {
        AppleXEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (AppleXEntry) -> Void) {
        completion(AppleXEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AppleXEntry>) -> Void) {
        completion(Timeline(entries: [AppleXEntry(date: Date())], policy: .never))
    }
}

struct AppleXStatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.applex.external.widget.status", provider: AppleXProvider()) { _ in
            AppleXStatusView()
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [Color(white: 0.07), .black],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("APPLEX IOS")
        .description("Acceso rápido al panel y sus controles.")
        .supportedFamilies([.systemSmall])
    }
}

struct AppleXStatusView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "bolt.shield.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
            Text("APPLEX")
                .font(.system(size: 16, weight: .heavy))
                .tracking(2)
                .foregroundStyle(.white)
            Text("IOS · DROP 04")
                .font(.system(size: 8, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(.white.opacity(0.55))
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

@main
struct AppleXWidgetBundle: WidgetBundle {
    var body: some Widget {
        AppleXStatusWidget()
    }
}

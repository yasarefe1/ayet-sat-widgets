import SwiftUI
import WidgetKit

enum ReadingFont: String, CaseIterable, Identifiable {
    case serif = "Apple New York Serif"
    case grotesk = "SF Pro Grotesk"
    case mono = "SF Mono"

    var id: Self { self }

    var design: Font.Design {
        switch self {
        case .serif: .serif
        case .grotesk: .default
        case .mono: .monospaced
        }
    }
}

let obsidian = Color(red: 5 / 255, green: 5 / 255, blue: 5 / 255)

struct GlassControls<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        if #available(iOS 26, *) {
            GlassEffectContainer(spacing: 4) { content() }
        } else {
            content()
        }
    }
}

struct GlassButton: ViewModifier {
    var compact = false

    func body(content: Content) -> some View {
        let label = content
            .fontWeight(.medium)
            .padding(.horizontal, compact ? 8 : 14)
            .padding(.vertical, compact ? 5 : 9)
        if #available(iOS 26, *) {
            label.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 12))
        } else {
            label.background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12).strokeBorder(.primary.opacity(0.18))
                }
        }
    }
}

func preferences(group: String) -> UserDefaults {
    guard FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) != nil,
          let shared = UserDefaults(suiteName: group) else { return .standard }
    return shared
}

protocol WidgetSnapshot: TimelineEntry {
    init(date: Date)
}

struct SnapshotProvider<Entry: WidgetSnapshot>: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(Entry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry(date: .now)], policy: .never))
    }
}

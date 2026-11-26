import AppIntents
import SwiftUI
import WidgetKit

struct AyetEntry: WidgetSnapshot {
    let date: Date
    let index = Quran.settings.integer(forKey: "verse")
    let font = ReadingFont(rawValue: Quran.settings.string(forKey: "font") ?? "") ?? .serif
    let paper = Quran.settings.bool(forKey: "paper")
}

struct AyetWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AyetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let verse = Quran.verse(at: entry.index) {
                Text(family == .accessoryRectangular ? verse.reference : verse.reference + " · " + verse.progress)
                    .font(.caption2).lineLimit(1)
                Text(verse.text)
                    .font(.system(family == .systemLarge ? .title2 : .caption, design: entry.font.design))
                    .frame(maxHeight: .infinity, alignment: .topLeading)
                GlassControls {
                    HStack(spacing: 5) {
                        move("←", step: -1).disabled(entry.index == 0)
                            .accessibilityLabel("Önceki ayet")
                        move("Sonraki →", step: 1).disabled(entry.index >= Quran.verses.count - 1)
                    }
                }
            } else {
                Text("Meal yüklenemedi")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(entry.paper && family != .accessoryRectangular ? Color.black : Color.white)
        .containerBackground(for: .widget) {
            if family != .accessoryRectangular {
                entry.paper ? Color(red: 0.95, green: 0.92, blue: 0.85) : obsidian
            }
        }
    }

    private func move(_ title: String, step: Int) -> some View {
        Button(intent: MoveVerse(step: step, index: entry.index)) {
            Text(title).font(.caption2).modifier(GlassButton(compact: true))
        }.buttonStyle(.plain)
    }
}

@main
struct AyetWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Quran.kind, provider: SnapshotProvider<AyetEntry>()) {
            AyetWidgetView(entry: $0)
        }
        .configurationDisplayName("Ayet")
        .description("Diyanet mealiyle ayet ayet oku.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular])
    }
}

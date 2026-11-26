import SwiftUI
import WidgetKit

@main
struct AyetApp: App {
    var body: some Scene { WindowGroup { AyetScreen() } }
}

struct AyetScreen: View {
    @AppStorage("verse", store: Quran.settings) private var index = 0
    @AppStorage("font", store: Quran.settings) private var font = ReadingFont.serif
    @AppStorage("paper", store: Quran.settings) private var paper = false
    @AppStorage("favorites", store: Quran.settings) private var favorites = ""
    @State private var filter = ""
    @State private var showFavorites = false

    private var saved: Set<Int> {
        Set(favorites.split(separator: ",").compactMap { Int($0) })
    }

    private var selection: [Verse] {
        (showFavorites ? Quran.verses.filter { saved.contains($0.id) } : Quran.surahs)
            .filter { filter.isEmpty || $0.reference.localizedStandardContains(filter)
                || String($0.surah) == filter
                || (showFavorites && $0.text.localizedStandardContains(filter)) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Ayet").font(.system(.largeTitle, design: font.design, weight: .bold))
                if let verse = Quran.verse(at: index) {
                    Text(verse.reference + " · " + verse.progress).font(.footnote)
                    Text(verse.text).font(.system(.title2, design: font.design))
                        .textSelection(.enabled)
                    GlassControls {
                        HStack {
                            action("←") { select(index - 1) }.disabled(index == 0)
                            action("Sonraki →") { select(index + 1) }
                                .disabled(index >= Quran.verses.count - 1)
                            action(saved.contains(verse.id) ? "Favoriden çıkar" : "Favorile") {
                                var ids = saved
                                if ids.remove(verse.id) == nil { ids.insert(verse.id) }
                                favorites = ids.sorted().map(String.init).joined(separator: ",")
                            }
                        }
                    }
                }
                GlassControls {
                    HStack {
                        Menu {
                            Picker("Yazı tipi", selection: $font) {
                                ForEach(ReadingFont.allCases) { Text($0.rawValue).tag($0) }
                            }
                        } label: { Text("Yazı tipi").modifier(GlassButton()) }
                        action(paper ? "Kağıt" : "Obsidian") { paper.toggle() }
                        action("Sıfırla") { select(0) }
                    }
                }
                GlassControls {
                    HStack {
                        action("Sureler") { showFavorites = false }
                        action("Favoriler") { showFavorites = true }
                    }
                }
                TextField(showFavorites ? "Favorilerde ara" : "Sure ara", text: $filter)
                    .textFieldStyle(.roundedBorder)
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(selection) { verse in
                        action(showFavorites ? verse.reference : "\(verse.surah) · \(verse.name)") {
                            select(verse.id - 1)
                        }
                    }
                }
            }.padding(20).frame(maxWidth: 650)
        }
        .frame(maxWidth: .infinity)
        .background((paper ? Color(red: 0.95, green: 0.92, blue: 0.85) : obsidian).ignoresSafeArea())
        .preferredColorScheme(paper ? .light : .dark)
        .onChange(of: font) { _, _ in reload() }
        .onChange(of: paper) { _, _ in reload() }
    }

    private func select(_ newIndex: Int) {
        index = max(0, min(Quran.verses.count - 1, newIndex))
        reload()
    }

    private func reload() { WidgetCenter.shared.reloadTimelines(ofKind: Quran.kind) }

    private func action(_ title: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) { Text(title).modifier(GlassButton()) }.buttonStyle(.plain)
    }
}

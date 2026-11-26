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
    @State private var showLibrary = false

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
            VStack(alignment: .leading, spacing: 36) {
                HStack {
                    Text("Ayet").font(.headline)
                    Spacer()
                    GlassControls {
                        HStack(spacing: 12) {
                            action("Sureler") { showLibrary = true }
                            options
                        }
                    }
                }

                if let verse = Quran.verse(at: index) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(verse.reference)
                            Spacer()
                            Text(verse.progress).monospacedDigit()
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                        Text(verse.text)
                            .font(.system(.largeTitle, design: font.design))
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    GlassControls {
                        HStack(spacing: 12) {
                            action("←") { select(index - 1) }
                                .disabled(index == 0)
                                .accessibilityLabel("Önceki ayet")
                            action("Sonraki →") { select(index + 1) }
                                .disabled(index >= Quran.verses.count - 1)
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 32)
            .frame(maxWidth: 600)
        }
        .frame(maxWidth: .infinity)
        .background(backdrop.ignoresSafeArea())
        .preferredColorScheme(paper ? .light : .dark)
        .sheet(isPresented: $showLibrary) { library }
        .onChange(of: font) { _, _ in reload() }
        .onChange(of: paper) { _, _ in reload() }
    }

    private var backdrop: Color {
        paper ? Color(red: 0.95, green: 0.92, blue: 0.85) : obsidian
    }

    private var options: some View {
        Menu {
            if let verse = Quran.verse(at: index) {
                Button(saved.contains(verse.id) ? "Favoriden çıkar" : "Favorile") {
                    var ids = saved
                    if ids.remove(verse.id) == nil { ids.insert(verse.id) }
                    favorites = ids.sorted().map(String.init).joined(separator: ",")
                }
            }
            Picker("Yazı tipi", selection: $font) {
                ForEach(ReadingFont.allCases) { Text($0.rawValue).tag($0) }
            }
            Picker("Zemin", selection: $paper) {
                Text("Obsidian").tag(false)
                Text("Kağıt").tag(true)
            }
            Button("Sıfırla") { select(0) }
        } label: {
            Text("Ayarlar").modifier(GlassButton())
        }
    }

    private var library: some View {
        NavigationStack {
            List(selection) { verse in
                Button {
                    select(verse.id - 1)
                    showLibrary = false
                } label: {
                    Text(showFavorites ? verse.reference : "\(verse.surah) · \(verse.name)")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .listRowBackground(backdrop)
            }
            .listStyle(.plain)
            .searchable(text: $filter, prompt: showFavorites ? "Favorilerde ara" : "Sure ara")
            .scrollContentBackground(.hidden)
            .background(backdrop)
            .navigationTitle(showFavorites ? "Favoriler" : "Sureler")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(showFavorites ? "Sureler" : "Favoriler") {
                        showFavorites.toggle()
                        filter = ""
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Bitti") { showLibrary = false }
                }
            }
        }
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

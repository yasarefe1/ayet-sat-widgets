import AppIntents
import SwiftUI

struct Verse: Identifiable {
    let id: Int
    let surah: Int
    let number: Int
    let name: String
    let text: String

    var reference: String { "\(name) \(surah):\(number)" }
    var progress: String { String(format: "%04d/6236", id) }
}

enum Quran {
    static let verses: [Verse] = {
        guard let url = Bundle.main.url(forResource: "quran_tr", withExtension: "tsv"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.split(separator: "\n").compactMap { row in
            let fields = row.split(separator: "\t", maxSplits: 4)
            guard fields.count == 5, let id = Int(fields[0]), let surah = Int(fields[1]),
                  let number = Int(fields[2]) else { return nil }
            return Verse(id: id, surah: surah, number: number,
                         name: String(fields[3]), text: String(fields[4]))
        }
    }()

    static let surahs = verses.filter { $0.number == 1 }
    static let settings = preferences(group: "group.com.yasarefe.ayet")
    static let kind = "AyetWidget"

    static func verse(at index: Int) -> Verse? {
        verses.indices.contains(index) ? verses[index] : verses.first
    }
}

struct MoveVerse: AppIntent {
    static let title: LocalizedStringResource = "Ayeti değiştir"
    static let openAppWhenRun = false

    @Parameter(title: "Yön") var step: Int
    @Parameter(title: "Gösterilen konum") var index: Int

    init() {}

    init(step: Int, index: Int) {
        self.step = step
        self.index = index
    }

    func perform() async throws -> some IntentResult {
        let current = Quran.settings.integer(forKey: "verse")
        if current == index, let verse = Quran.verse(at: current) {
            let next = verse.id - 1 + (step < 0 ? -1 : 1)
            Quran.settings.set(max(0, min(Quran.verses.count - 1, next)), forKey: "verse")
        }
        return .result()
    }
}

import AppIntents
import SwiftUI

enum Category: String, Codable, CaseIterable, Identifiable, AppEnum {
    case vocab = "Vocab"
    case math = "Math"
    case grammar = "Grammar"

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Kategori"
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .vocab: "Vocab", .math: "Math", .grammar: "Grammar"
    ]
    var id: Self { self }
}

struct Question: Codable, Identifiable {
    let id: String
    let category: Category
    let prompt: String
    let options: [String]
    let correct: Int
    let explanation: String

    func optionLabel(_ index: Int) -> String {
        let option = options[index]
        let visible = option.trimmingCharacters(in: .whitespaces)
        return visible.isEmpty ? "Boşluk" : visible
    }
}

struct QuizState: Codable {
    var category: Category?
    var index = 0
    var answer: Int?
    var attempts = 0
    var hits = 0
    var streak = 0
    var custom: [Question] = []

    func question() -> Question? {
        let all = Quiz.bundled + custom
        let filtered = all.filter { category == nil || $0.category == category }
        return filtered.isEmpty ? nil : filtered[max(0, index) % filtered.count]
    }

    mutating func submit(_ option: Int, questionID: String) {
        guard answer == nil, let question = question(), question.id == questionID,
              question.options.indices.contains(option) else { return }
        answer = option
        attempts += 1
        if option == question.correct {
            hits += 1
            streak += 1
        } else {
            streak = 0
        }
    }

    mutating func next(questionID: String) {
        guard answer != nil, question()?.id == questionID else { return }
        index += 1
        answer = nil
    }
}

enum Quiz {
    static let settings = preferences(group: "group.com.yasarefe.satbite")
    static let kind = "SATBiteWidget"
    static let letters = ["A", "B", "C", "D"]

    static let bundled: [Question] = {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let questions = try? JSONDecoder().decode([Question].self, from: data)
        else { return [] }
        // Interleave categories so the unfiltered quiz covers all three from the start.
        return (0..<20).flatMap { position in
            Category.allCases.compactMap { category in
                let items = questions.filter { $0.category == category }
                return items.indices.contains(position) ? items[position] : nil
            }
        }
    }()

    static func decode(_ data: Data) -> QuizState {
        (try? JSONDecoder().decode(QuizState.self, from: data)) ?? QuizState()
    }

    static var state: QuizState {
        decode(settings.data(forKey: "quiz") ?? Data())
    }

    static func encode(_ state: QuizState) throws -> Data {
        try JSONEncoder().encode(state)
    }
}

struct QuizAction: AppIntent {
    static let title: LocalizedStringResource = "SATBite soru eylemi"
    static let openAppWhenRun = false

    @Parameter(title: "Soru") var questionID: String
    @Parameter(title: "Seçenek") var option: Int

    init() {}

    init(questionID: String, option: Int) {
        self.questionID = questionID
        self.option = option
    }

    func perform() async throws -> some IntentResult {
        var state = Quiz.state
        if option == -1 {
            state.next(questionID: questionID)
        } else {
            state.submit(option, questionID: questionID)
        }
        Quiz.settings.set(try Quiz.encode(state), forKey: "quiz")
        return .result()
    }
}

import AppIntents
import SwiftUI
import WidgetKit

struct QuizEntry: WidgetSnapshot {
    let date: Date
    let state = Quiz.state
    let font = ReadingFont(rawValue: Quiz.settings.string(forKey: "font") ?? "") ?? .grotesk
}

struct QuizWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: QuizEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let question = entry.state.question() {
                if family == .systemLarge {
                    Text(question.category.rawValue).font(.caption2)
                }
                Text(question.prompt)
                    .font(.system(family == .systemLarge ? .headline : .caption, design: entry.font.design))
                    .lineLimit(family == .systemLarge ? 8 : 3)
                if let answer = entry.state.answer {
                    Text(answer == question.correct ? "Doğru" : "Yanlış · Doğru şık \(Quiz.letters[question.correct])")
                        .font(.caption2.bold())
                    Text(question.explanation).font(.system(.caption2, design: entry.font.design))
                        .lineLimit(family == .systemLarge ? 6 : 2)
                    GlassControls { button("Sonraki →", question: question, option: -1) }
                } else {
                    GlassControls {
                        VStack(spacing: 4) {
                            if family == .systemLarge {
                                ForEach(question.options.indices, id: \.self) { option in
                                    choice(question, option: option)
                                }
                            } else {
                                HStack(spacing: 4) { choice(question, option: 0); choice(question, option: 1) }
                                HStack(spacing: 4) { choice(question, option: 2); choice(question, option: 3) }
                            }
                        }
                    }
                }
            } else {
                Text("Soru yüklenemedi")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(.white)
        .containerBackground(for: .widget) { obsidian }
    }

    private func choice(_ question: Question, option: Int) -> some View {
        button("\(Quiz.letters[option]) · \(question.optionLabel(option))", question: question, option: option)
    }

    private func button(_ title: String, question: Question, option: Int) -> some View {
        Button(intent: QuizAction(questionID: question.id, option: option)) {
            Text(title).font(.system(.caption2, design: entry.font.design))
                .lineLimit(family == .systemLarge ? 3 : 2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .modifier(GlassButton(compact: true))
        }.buttonStyle(.plain)
    }
}

@main
struct SATBiteWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Quiz.kind, provider: SnapshotProvider<QuizEntry>()) {
            QuizWidgetView(entry: $0)
        }
        .configurationDisplayName("SATBite")
        .description("Digital SAT pratiği.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

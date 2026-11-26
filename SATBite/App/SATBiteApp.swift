import SwiftUI
import WidgetKit

@main
struct SATBiteApp: App {
    var body: some Scene { WindowGroup { QuizScreen() } }
}

struct QuizScreen: View {
    @AppStorage("quiz", store: Quiz.settings) private var data = Data()
    @AppStorage("font", store: Quiz.settings) private var font = ReadingFont.grotesk
    @State private var adding = false
    @State private var saveError = false

    private var state: QuizState { Quiz.decode(data) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("SATBite").font(.system(.largeTitle, design: font.design, weight: .bold))
                    Spacer()
                    GlassControls {
                        action("+") { adding = true }.accessibilityLabel("Soru ekle")
                    }
                }
                Text("Seri \(state.streak)  ·  İsabet \(state.hits)/\(state.attempts)")
                    .font(.system(.subheadline, design: font.design))
                GlassControls {
                    HStack {
                        Menu {
                            action("Tümü") { filter(nil) }
                            ForEach(Category.allCases) { category in
                                action(category.rawValue) { filter(category) }
                            }
                        } label: {
                            Text(state.category?.rawValue ?? "Tüm kategoriler").modifier(GlassButton())
                        }
                        Menu {
                            Picker("Yazı tipi", selection: $font) {
                                ForEach(ReadingFont.allCases) { Text($0.rawValue).tag($0) }
                            }
                        } label: { Text("Yazı tipi").modifier(GlassButton()) }
                    }
                }
                if let question = state.question() {
                    Text(question.category.rawValue).font(.caption)
                    Text(question.prompt).font(.system(.title2, design: font.design))
                    GlassControls {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(question.options.indices, id: \.self) { index in
                                action("\(Quiz.letters[index]) · \(question.optionLabel(index))") {
                                    update { $0.submit(index, questionID: question.id) }
                                }.disabled(state.answer != nil)
                            }
                        }
                    }
                    if let answer = state.answer {
                        Text(answer == question.correct ? "Doğru" : "Yanlış · Doğru şık \(Quiz.letters[question.correct])")
                            .fontWeight(.semibold)
                        Text(question.explanation).font(.system(.body, design: font.design))
                        GlassControls {
                            action("Sonraki →") { update { $0.next(questionID: question.id) } }
                        }
                    }
                } else {
                    Text("Soru bulunamadı")
                }
            }.padding(20).frame(maxWidth: 650)
        }
        .frame(maxWidth: .infinity)
        .background(obsidian.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .sheet(isPresented: $adding) {
            NewQuestion { question in update { $0.custom.append(question) } }
        }
        .alert("Soru kaydedilemedi", isPresented: $saveError) { Button("Tamam", role: .cancel) {} }
        .onChange(of: font) { _, _ in reload() }
    }

    private func filter(_ category: Category?) {
        update {
            guard $0.category != category else { return }
            $0.category = category
            $0.index = 0
            $0.answer = nil
        }
    }

    private func update(_ change: (inout QuizState) -> Void) {
        var value = Quiz.state
        change(&value)
        do {
            data = try Quiz.encode(value)
            reload()
        } catch {
            saveError = true
        }
    }

    private func reload() { WidgetCenter.shared.reloadTimelines(ofKind: Quiz.kind) }

    private func action(_ title: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Text(title).font(.system(.body, design: font.design)).modifier(GlassButton())
        }.buttonStyle(.plain)
    }
}

struct NewQuestion: View {
    @Environment(\.dismiss) private var dismiss
    @State private var category = Category.vocab
    @State private var prompt = ""
    @State private var options = ["", "", "", ""]
    @State private var correct = 0
    @State private var explanation = ""
    let save: (Question) -> Void

    private var valid: Bool {
        let values = options.map(trim)
        return !trim(prompt).isEmpty && !trim(explanation).isEmpty
            && values.allSatisfy { !$0.isEmpty } && Set(values).count == 4
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Kategori", selection: $category) {
                    ForEach(Category.allCases) { Text($0.rawValue).tag($0) }
                }
                TextField("Soru", text: $prompt, axis: .vertical)
                ForEach(options.indices, id: \.self) { index in
                    TextField(Quiz.letters[index], text: $options[index])
                }
                Picker("Doğru şık", selection: $correct) {
                    ForEach(Quiz.letters.indices, id: \.self) { Text(Quiz.letters[$0]).tag($0) }
                }
                TextField("Türkçe açıklama", text: $explanation, axis: .vertical)
                GlassControls {
                    HStack {
                        Button { dismiss() } label: { Text("Vazgeç").modifier(GlassButton()) }
                        Button {
                            save(Question(id: UUID().uuidString, category: category,
                                          prompt: trim(prompt), options: options.map(trim),
                                          correct: correct, explanation: trim(explanation)))
                            dismiss()
                        } label: { Text("Kaydet").modifier(GlassButton()) }
                        .disabled(!valid)
                    }.buttonStyle(.plain)
                }
            }
            .scrollContentBackground(.hidden)
            .background(obsidian)
            .navigationTitle("Soru ekle")
        }
        .preferredColorScheme(.dark)
    }

    private func trim(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

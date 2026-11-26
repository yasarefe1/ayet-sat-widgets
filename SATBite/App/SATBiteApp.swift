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
                    Text("SATBite").font(.headline)
                    Spacer()
                    GlassControls {
                        HStack(spacing: 12) {
                            action("+") { adding = true }.accessibilityLabel("Soru ekle")
                            options
                        }
                    }
                }
                if let question = state.question() {
                    HStack {
                        Text(question.category.rawValue)
                        Spacer()
                        Text("Seri \(state.streak) · İsabet \(state.hits)/\(state.attempts)")
                            .monospacedDigit()
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 20)
                    Text(question.prompt)
                        .font(.system(.title, design: font.design))
                        .fixedSize(horizontal: false, vertical: true)

                    if state.answer == nil {
                        GlassControls {
                            VStack(spacing: 12) {
                                ForEach(question.options.indices, id: \.self) { index in
                                    Button {
                                        update { $0.submit(index, questionID: question.id) }
                                    } label: {
                                        HStack(spacing: 14) {
                                            Text(Quiz.letters[index]).font(.footnote.monospaced())
                                                .foregroundStyle(.secondary)
                                            Text(question.optionLabel(index))
                                        }
                                        .frame(maxWidth: .infinity, minHeight: 34, alignment: .leading)
                                        .modifier(GlassButton())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .font(.system(.body, design: font.design))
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
            }.padding(24).frame(maxWidth: 600)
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

    private var options: some View {
        Menu {
            Menu("Kategori") {
                Button("Tümü") { filter(nil) }
                ForEach(Category.allCases) { category in
                    Button(category.rawValue) { filter(category) }
                }
            }
            Picker("Yazı tipi", selection: $font) {
                ForEach(ReadingFont.allCases) { Text($0.rawValue).tag($0) }
            }
        } label: {
            Text("Ayarlar").modifier(GlassButton())
        }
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

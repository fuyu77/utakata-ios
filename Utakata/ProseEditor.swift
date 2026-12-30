import SwiftUI

struct ProseEditor: View {
    let original: Prose
    let isNew: Bool
    let save: (Prose) -> Void
    @State private var draft: Prose
    @Environment(\.dismiss) private var dismiss
    @FocusState private var titleFocused: Bool
    @FocusState private var textFocused: Bool
    @State private var confirming = false
    @State private var resumeTitle = false
    @State private var resumeText = false

    init(original: Prose, isNew: Bool, save: @escaping (Prose) -> Void) {
        self.original = original
        self.isNew = isNew
        self.save = save
        _draft = State(initialValue: original)
    }

    private var normalized: Prose {
        var value = draft
        value.title = value.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return value
    }

    private func close() {
        guard normalized != original else { dismiss(); return }
        resumeTitle = titleFocused
        resumeText = textFocused
        titleFocused = false
        textFocused = false
        confirming = true
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 20) {
                ScrollView {
                    LabeledTextField(label: "タイトル（任意）", text: $draft.title, focused: $titleFocused)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(maxHeight: 110)

                TextEditor(text: $draft.text)
                    .font(.custom(Typography.mincho, size: Typography.textSize))
                    .lineSpacing(7)
                    .padding(.horizontal, -5)
                    .focused($textFocused)
                    .accessibilityLabel("文章")
                    .scrollDismissesKeyboard(.interactively)
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .frame(maxWidth: 568)

            EditorBar(title: "文章", close: close, action: isNew ? "追加" : "完了",
                      enabled: !draft.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) {
                save(normalized)
            }
        }
        .onAppear { if isNew { textFocused = true } }
        .accessibilityAction(.escape, close)
        .confirmationModal("変更を破棄しますか？", isPresented: $confirming,
                           confirm: "破棄する", role: .destructive, action: { dismiss() }) {
            titleFocused = resumeTitle
            textFocused = resumeText
        }
    }
}

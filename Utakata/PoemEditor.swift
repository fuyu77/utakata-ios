import SwiftUI

struct PoemEditor: View {
    private let save: ([Poem.Part]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var input: PoemInput
    @State private var reading = false
    @State private var rubyRange: NSRange?
    @State private var ruby = ""
    @FocusState private var enteringRuby: Bool

    init(poem: Poem? = nil, save: @escaping ([Poem.Part]) -> Void) {
        self.save = save
        _input = State(initialValue: PoemInput(parts: poem?.body ?? []))
    }

    private var preview: [Poem.Part] {
        guard let rubyRange, !ruby.isEmpty else { return input.parts }
        return input.previewRuby(ruby, in: rubyRange)
    }

    var body: some View {
        if reading {
            VStack(spacing: 0) {
                paper
                controls
            }
        } else {
            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    PoemTextView(input: input)
                        .task { input.view.becomeFirstResponder() }
                        .padding(.horizontal, 19)
                        .padding(.vertical, 17)
                        .allowsHitTesting(rubyRange == nil)
                    controls.padding(.bottom, 8)
                }
                Divider().padding(.vertical, 24)
                paper.frame(width: 82)
            }
            .tint(.primary)
        }
    }

    private var paper: some View {
        Paper(verses: [Verse(parts: preview)], liked: .constant([]), bottomInset: 0,
              onReading: { _ in }, previewCursor: reading ? nil : input.cursor,
              onTapPaper: toggleReading)
            .accessibilityHint(reading ? "タップして編集" : "タップして一首を読む")
    }

    private func toggleReading() {
        guard rubyRange == nil, !input.isBlank || reading else { return }
        if reading {
            reading = false
        } else {
            input.view.resignFirstResponder()
            reading = true
        }
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button {
                if rubyRange != nil { finishRuby(apply: false) }
                else { dismiss() }
            } label: { BarIcon.close }
            .accessibilityLabel(rubyRange == nil ? "変更を破棄して閉じる" : "読みを戻す")
            Spacer(minLength: 4)
            if let rubyRange {
                Text((input.view.text as NSString).substring(with: rubyRange))
                    .lineLimit(1).frame(maxWidth: 72, alignment: .trailing)
                Divider().frame(height: 18).padding(.horizontal, 12)
                TextField("よみ", text: $ruby)
                    .focused($enteringRuby)
                    .submitLabel(.done)
                    .onSubmit { finishRuby(apply: true) }
                    .task { enteringRuby = true }
            } else if reading {
                Button(action: toggleReading) { BarIcon.pencil }
                    .accessibilityLabel("編集")
            } else {
                notationTools
            }
            Spacer(minLength: 4)
            Button {
                if rubyRange != nil {
                    finishRuby(apply: true)
                } else {
                    input.view.unmarkText()
                    save(input.parts)
                    dismiss()
                }
            } label: { BarIcon.check }
            .disabled(rubyRange == nil ? input.isBlank : rubyIsBlank)
            .accessibilityLabel(rubyRange == nil ? "短歌を保存" : "ルビを振る")
        }
        .font(.custom("HiraMinProN-W3", size: 16))
        .buttonStyle(EditorButtonStyle())
        .padding(.horizontal, 2)
        .frame(height: BottomBar.height)
        .glassEffect(.regular, in: Capsule())
        .padding(.horizontal, 12)
    }

    private var notationTools: some View {
        HStack(spacing: 4) {
            Button("ルビ") {
                ruby = input.reading ?? ""
                rubyRange = input.target
            }
            Button("縦中横") { input.combine() }
            if input.hasNotation {
                Button("解除") { input.clear() }
            }
        }
        .tracking(1)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .disabled(input.target.length == 0)
    }

    private var rubyIsBlank: Bool {
        ruby.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func finishRuby(apply: Bool) {
        guard let rubyRange else { return }
        if apply && !rubyIsBlank { input.setRuby(ruby, in: rubyRange) }
        self.rubyRange = nil
        input.view.becomeFirstResponder()
    }
}

private struct EditorButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(enabled ? (configuration.isPressed ? 0.45 : 1) : 0.3)
    }
}

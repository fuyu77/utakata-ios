import SwiftUI

struct PoemEditor: View {
    private let original: [Poem.Part]
    private let save: ([Poem.Part]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var input: PoemInput
    @State private var rubyText = ""
    @State private var confirmingDiscard = false
    @State private var resumeAfterDiscard = false
    @State private var selectionHint: String?
    @FocusState private var rubyFocused: Bool

    init(parts: [Poem.Part] = [], save: @escaping ([Poem.Part]) -> Void) {
        self.save = save
        let input = PoemInput(parts: parts)
        original = input.parts
        _input = State(initialValue: input)
    }

    private var pending: PoemInput.PendingNotation? { input.pending }

    private var change: PoemInput.Change? {
        guard let pending else { return nil }
        switch pending.kind {
        case .ruby: return rubyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : .ruby(rubyText)
        case .combine: return .combine
        }
    }

    private var preview: [Poem.Part] {
        guard let pending, let change else { return input.parts }
        return input.preview(change, in: pending.range)
    }

    var body: some View {
        editor
            .accessibilityAction(.escape, close)
            .confirmationModal("変更を破棄しますか？", isPresented: $confirmingDiscard,
                               confirm: "破棄する", role: .destructive, action: { dismiss() }) {
                if resumeAfterDiscard { input.view.becomeFirstResponder() }
            }
    }

    private var editor: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                PoemTextView(input: input)
                    .task { input.view.becomeFirstResponder() }
                    .padding(.horizontal, 19)
                    .padding(.vertical, 17)
                    .allowsHitTesting(pending == nil)
                    .accessibilityHidden(pending != nil)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .background {
                        Color.clear.contentShape(Rectangle()).onTapGesture(perform: tapManuscriptSpace)
                            .accessibilityHidden(true)
                    }
                Divider().padding(.vertical, 24)
                paper.frame(width: 82)
            }
            controls.padding(.bottom, 8)
        }
        .tint(.primary)
    }

    private var paper: some View {
        let cursor = pending.map { NSMaxRange($0.range) } ?? input.cursor
        return Paper(verses: [Verse(parts: preview)], liked: .constant([]),
                     onReading: { _ in }, previewCursor: cursor,
                     onPreviewInteraction: dismissKeyboard)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("プレビュー")
            .accessibilityValue(preview.reading)
            .accessibilityAction(named: "キーボードを閉じる", dismissKeyboard)
    }

    private func tapManuscriptSpace() {
        switch pending?.kind {
        case nil, .combine:
            if input.view.isFirstResponder {
                input.view.resignFirstResponder()
            } else {
                input.view.becomeFirstResponder()
            }
        case .ruby:
            rubyFocused.toggle()
        }
    }

    private func dismissKeyboard() {
        rubyFocused = false
        input.view.resignFirstResponder()
    }

    private func close() {
        if pending != nil { finishNotation(apply: false) }
        else if input.parts == original { dismiss() }
        else {
            selectionHint = nil
            resumeAfterDiscard = input.view.isFirstResponder
            input.view.resignFirstResponder()
            confirmingDiscard = true
        }
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button(action: close) { BarIcon.close }
                .keyboardShortcut(confirmingDiscard ? nil : .cancelAction)
                .accessibilityLabel(pending.map { $0.kind.rawValue + "の編集を取り消す" } ?? "閉じる")
            Spacer(minLength: 4)
            if let pending {
                Text((input.view.text as NSString).substring(with: pending.range))
                    .lineLimit(1)
                    .frame(maxWidth: 72)
                    .fixedSize(horizontal: true, vertical: false)
                Divider().frame(height: 18).padding(.horizontal, 12)
                if pending.kind == .ruby {
                    TextField("ルビ", text: $rubyText)
                        .focused($rubyFocused)
                        .submitLabel(.done)
                        .onSubmit { finishNotation(apply: true, submittedFromKeyboard: true) }
                        .task { rubyFocused = true }
                } else {
                    Text("縦中横").lineLimit(1)
                }
            } else {
                notationTools
            }
            Spacer(minLength: 4)
            Button(pending == nil ? "保存" : "確定") {
                if pending != nil {
                    finishNotation(apply: true)
                } else {
                    input.view.unmarkText()
                    save(input.parts)
                    dismiss()
                }
            }
            .buttonStyle(ActionStyle(.emphasized))
            .disabled(pending == nil ? input.isBlank : change == nil)
            .accessibilityLabel(pending.map { $0.kind.rawValue + "を確定" } ?? "短歌を保存")
        }
        .actionBar()
        .overlay(alignment: .bottom) {
            if let selectionHint {
                Text(selectionHint)
                    .font(Typography.note)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.bottom, ControlLayout.barHeight + 8)
                    .allowsHitTesting(false)
                    .task(id: selectionHint) {
                        AccessibilityNotification.Announcement(selectionHint).post()
                        do { try await Task.sleep(for: .seconds(3)) } catch { return }
                        self.selectionHint = nil
                    }
            }
        }
        .onChange(of: input.target) { selectionHint = nil }
        .onChange(of: input.parts) { selectionHint = nil }
    }

    private var notationTools: some View {
        HStack(spacing: ControlLayout.barActionSpacing) {
            Button("ルビ") {
                guard input.target.length > 0 else {
                    selectionHint = "ルビを振る文字を選択してください"
                    return
                }
                rubyText = input.rubyText ?? ""
                input.pending = .init(kind: .ruby, range: input.rubyTarget)
            }
            Button("縦中横") {
                guard input.target.length > 0 else {
                    selectionHint = "縦中横にする文字を選択してください"
                    return
                }
                input.pending = .init(kind: .combine, range: input.combineTarget)
            }
            if input.hasNotation {
                Button("解除") { input.apply(.clear, in: input.target) }
            }
        }
        .buttonStyle(ActionStyle(.secondary))
        .minimumScaleFactor(0.8)
    }

    private func finishNotation(apply: Bool, submittedFromKeyboard: Bool = false) {
        guard let pending else { return }
        let notation = change
        // ルビ欄を外す前に本文へ入力を引き継ぎ、キーボードを閉じずに書き続ける。
        if rubyFocused || submittedFromKeyboard { input.view.becomeFirstResponder() }
        input.pending = nil
        if apply, let change = notation { input.apply(change, in: pending.range) }
    }
}

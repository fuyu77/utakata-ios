import SwiftUI

struct PoemEditor: View {
    private let original: [Poem.Part]
    private let save: ([Poem.Part]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var input: PoemInput
    @State private var reading = false
    @State private var ruby = ""
    @State private var confirmingDiscard = false
    @State private var resumeTyping = false
    @State private var selectionHint: String?
    @FocusState private var enteringRuby: Bool

    init(poem: Poem? = nil, save: @escaping ([Poem.Part]) -> Void) {
        self.save = save
        let input = PoemInput(parts: poem?.body ?? [])
        original = input.parts
        _input = State(initialValue: input)
    }

    private var pending: PoemInput.PendingNotation? { input.pending }

    private var change: PoemInput.Change? {
        guard let pending else { return nil }
        switch pending.kind {
        case .ruby: return ruby.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : .ruby(ruby)
        case .combine: return .combine
        }
    }

    private var preview: [Poem.Part] {
        guard let pending, let change else { return input.parts }
        return input.preview(change, in: pending.range)
    }

    var body: some View {
        editor
            .confirmationModal("変更を破棄しますか？", isPresented: $confirmingDiscard,
                               confirm: "破棄する", role: .destructive, action: { dismiss() }) {
                if resumeTyping { input.view.becomeFirstResponder() }
            }
    }

    private var editor: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                if !reading {
                    PoemTextView(input: input)
                        .task {
                            if pending == nil { input.view.becomeFirstResponder() }
                        }
                        .padding(.horizontal, 19)
                        .padding(.vertical, 17)
                        .allowsHitTesting(pending == nil)
                    Divider().padding(.vertical, 24)
                }
                paper.frame(width: reading ? nil : 82)
            }
            controls.padding(.bottom, reading ? 0 : 8)
        }
        .tint(.primary)
    }

    private var typing: Bool { enteringRuby || input.isEditing }

    private var keyboardLabel: String { typing ? "キーボードを隠す" : "キーボードを表示" }

    private func toggleKeyboard() {
        if typing {
            enteringRuby = false
            input.view.resignFirstResponder()
        } else if pending?.kind == .ruby {
            enteringRuby = true
        } else {
            input.view.becomeFirstResponder()
        }
    }

    private var paper: some View {
        let cursor = pending.map { NSMaxRange($0.range) } ?? input.cursor
        return Paper(verses: [Verse(parts: preview)], liked: .constant([]), bottomInset: 0,
                     onReading: { _ in }, previewCursor: reading ? 0 : cursor,
                     onTapPaper: toggleReading)
            .accessibilityHint(reading ? "タップして編集" : "タップして一首を読む")
    }

    private func toggleReading() {
        guard !input.isBlank || reading else { return }
        if !reading {
            enteringRuby = false
            input.view.resignFirstResponder()
        }
        reading.toggle()
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button {
                if pending != nil { finishNotation(apply: false) }
                else if input.parts == original { dismiss() }
                else {
                    selectionHint = nil
                    resumeTyping = input.view.isFirstResponder
                    input.view.resignFirstResponder()
                    confirmingDiscard = true
                }
            } label: { BarIcon.close }
            .accessibilityLabel(pending.map { $0.kind.rawValue + "の編集を取り消す" } ?? "閉じる")
            Spacer(minLength: 4)
            if reading {
                Button(action: toggleReading) { BarIcon.pencil }
                    .accessibilityLabel(pending.map { $0.kind.rawValue + "の編集に戻る" } ?? "編集")
            } else if let pending {
                Text((input.view.text as NSString).substring(with: pending.range))
                    .lineLimit(1)
                    .frame(maxWidth: 72)
                    .fixedSize(horizontal: true, vertical: false)
                Divider().frame(height: 18).padding(.horizontal, 12)
                if pending.kind == .ruby {
                    TextField("よみ", text: $ruby)
                        .focused($enteringRuby)
                        .submitLabel(.done)
                        .onSubmit { finishNotation(apply: true) }
                        .task { enteringRuby = true }
                } else {
                    Text("縦中横").lineLimit(1)
                }
            } else {
                notationTools
            }
            Spacer(minLength: 4)
            if !reading && pending?.kind != .combine {
                Button(action: toggleKeyboard) {
                    Image(systemName: typing ? "keyboard.chevron.compact.down" : "keyboard")
                }
                .accessibilityLabel(keyboardLabel)
            }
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
            .padding(.trailing, 5)
            .disabled(pending == nil ? input.isBlank : change == nil)
            .accessibilityLabel(pending.map { $0.kind.rawValue + "を確定" } ?? "短歌を保存")
        }
        .font(Typography.action)
        .buttonStyle(ActionStyle())
        .padding(.horizontal, ControlLayout.barInset)
        .frame(height: ControlLayout.barHeight)
        .barSurface()
        .padding(.horizontal, ControlLayout.barMargin)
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
        .onChange(of: reading) { selectionHint = nil }
    }

    private var notationTools: some View {
        HStack(spacing: 4) {
            Button("ルビ") {
                guard input.target.length > 0 else {
                    selectionHint = "ルビを振る文字を選択してください"
                    return
                }
                resumeTyping = input.isEditing
                ruby = input.reading ?? ""
                input.pending = .init(kind: .ruby, range: input.rubyTarget)
            }
            Button("縦中横") {
                guard input.target.length > 0 else {
                    selectionHint = "縦中横にする文字を選択してください"
                    return
                }
                resumeTyping = input.isEditing
                input.pending = .init(kind: .combine, range: input.target)
                input.view.resignFirstResponder()
            }
            if input.hasNotation {
                Button("解除") { input.apply(.clear, in: input.target) }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private func finishNotation(apply: Bool) {
        guard let pending else { return }
        if apply, let change { input.apply(change, in: pending.range) }
        enteringRuby = false
        input.pending = nil
        if reading {
            reading = false
        } else if resumeTyping {
            input.view.becomeFirstResponder()
        }
    }
}

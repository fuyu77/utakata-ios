import SwiftUI

struct PoemEditor: View {
    private let original: [Poem.Part]
    private let addDraft: (([Poem.Part]) -> Void)?
    private let save: ([Poem.Part]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var input: PoemInput
    @State private var reading = false
    @State private var ruby = ""
    @State private var confirmingDiscard = false
    @State private var selectionHint: String?
    @FocusState private var enteringRuby: Bool

    init(parts: [Poem.Part] = [], addDraft: (([Poem.Part]) -> Void)? = nil,
         save: @escaping ([Poem.Part]) -> Void) {
        self.addDraft = addDraft
        self.save = save
        let input = PoemInput(parts: parts)
        original = input.parts
        _input = State(initialValue: input)
    }

    private var saveLabel: String { original.isEmpty ? "保存" : "上書き" }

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
                        .allowsHitTesting(pending == nil)
                    if !original.isEmpty, pending == nil, input.target.length > 0 {
                        notationTools.editingBar().padding(.bottom, 8)
                    }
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
        guard pending == nil, !input.isBlank || reading else { return }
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
                if pending != nil { finishNotation(apply: false) }
                else if input.parts != original { confirmingDiscard = true }
                else { dismiss() }
            } label: { BarIcon.close }
            .accessibilityLabel(pending.map { $0.kind.rawValue + "の編集を取り消す" } ?? "閉じる")
            .confirmationDialog("変更を破棄しますか？", isPresented: $confirmingDiscard, titleVisibility: .visible) {
                Button("変更を破棄", role: .destructive) { dismiss() }
                Button("編集を続ける", role: .cancel) {}
            }
            Spacer(minLength: 4)
            if let pending {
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
            } else if reading {
                Button(action: toggleReading) { BarIcon.pencil }
                    .accessibilityLabel("編集")
            } else if original.isEmpty {
                notationTools
            }
            if pending == nil, let addDraft {
                Button("新しい案として保存") { commit(addDraft) }
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .disabled(input.isBlank || input.parts == original)
            }
            Spacer(minLength: 4)
            Button(pending == nil ? saveLabel : "確定") {
                if pending != nil {
                    finishNotation(apply: true)
                } else {
                    commit(save)
                }
            }
            .buttonStyle(GlassActionButtonStyle())
            .padding(.trailing, 5)
            .disabled(pending == nil ? input.isBlank || input.parts == original : change == nil)
            .accessibilityLabel(pending.map { $0.kind.rawValue + "を確定" } ?? saveLabel)
        }
        .editingBar()
        .overlay(alignment: .bottom) {
            if let selectionHint {
                Text(selectionHint)
                    .font(.custom("HiraMinProN-W3", size: 14))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.bottom, BottomBar.height + 8)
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

    private func commit(_ action: ([Poem.Part]) -> Void) {
        input.view.unmarkText()
        action(input.parts)
        dismiss()
    }

    private var notationTools: some View {
        HStack(spacing: 4) {
            Button("ルビ") {
                guard input.target.length > 0 else {
                    selectionHint = "ルビを振る文字を選択してください"
                    return
                }
                ruby = input.reading ?? ""
                input.pending = .init(kind: .ruby, range: input.rubyTarget)
            }
            Button("縦中横") {
                guard input.target.length > 0 else {
                    selectionHint = "縦中横にする文字を選択してください"
                    return
                }
                input.pending = .init(kind: .combine, range: input.target)
            }
            if input.hasNotation {
                Button("解除") { input.apply(.clear, in: input.target) }
            }
        }
        .tracking(1)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    private func finishNotation(apply: Bool) {
        guard let pending else { return }
        if apply, let change { input.apply(change, in: pending.range) }
        input.pending = nil
        input.view.becomeFirstResponder()
    }
}

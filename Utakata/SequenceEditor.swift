import SwiftUI

struct SequenceEditor: View {
    let save: (PoemSequence) -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(\.dismiss) private var dismiss
    @State private var original: PoemSequence
    @State private var draft: PoemSequence
    @State private var focusTitleOnAppear: Bool
    @State private var choosing = false
    @State private var composing = false
    @State private var createdPoem = false
    @State private var confirmingDiscard = false
    @State private var resumeTitle = false
    @FocusState private var focused: Bool

    init(original: PoemSequence? = nil, save: @escaping (PoemSequence) -> Void) {
        let sequence = original ?? PoemSequence(title: "")
        self.save = save
        _original = State(initialValue: sequence)
        _draft = State(initialValue: sequence)
        _focusTitleOnAppear = State(initialValue: original == nil)
    }

    private var trimmed: PoemSequence {
        var result = draft
        result.title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return result
    }

    private var candidates: [Poem] {
        works.newestFirst.filter { !draft.poemIDs.contains($0.id) }
    }

    private func close() {
        if trimmed == original && !createdPoem {
            dismiss()
        } else {
            resumeTitle = focused
            focused = false
            confirmingDiscard = true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    LabeledTextField(label: "タイトル", text: $draft.title)
                        .focused($focused)
                        .padding(.horizontal, 12)

                    HStack(spacing: ControlLayout.barActionSpacing) {
                        Button("短歌を選ぶ") {
                            focused = false
                            choosing = true
                        }
                        .disabled(candidates.isEmpty)
                        Button("短歌を作る") {
                            focused = false
                            composing = true
                        }
                    }
                    .buttonStyle(ActionStyle(.emphasized))

                    VStack(spacing: 0) {
                        ForEach(works.poems(in: draft)) { poem in
                            HStack(spacing: 8) {
                                Button {
                                    focused = false
                                    draft.poemIDs.removeAll { $0 == poem.id }
                                } label: {
                                    Image(systemName: "minus.circle").font(.system(size: 16, weight: .light))
                                }
                                .buttonStyle(ActionStyle())
                                .accessibilityLabel("連作から外す")
                                .accessibilityValue(poem.body.map(\.text).joined())
                                HorizontalPoem(parts: poem.body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 20)
                        }
                    }
                }
                .frame(maxWidth: 544)
                .padding(.horizontal, 12)
                .padding(.top, 44)
            }
            .scrollDismissesKeyboard(.immediately)
            SequenceBar(title: "連作", close: close, action: "保存", enabled: !trimmed.title.isEmpty) {
                save(trimmed)
            }
        }
        .tint(.primary)
        .onAppear {
            if focusTitleOnAppear {
                focused = true
                focusTitleOnAppear = false
            }
        }
        .accessibilityAction(.escape, close)
        .confirmationModal("変更を破棄しますか？",
                           message: createdPoem ? "作成した短歌は削除されません。" : nil,
                           isPresented: $confirmingDiscard,
                           confirm: "破棄する", role: .destructive, action: { dismiss() }) {
            focused = resumeTitle
        }
        .fullScreenCover(isPresented: $composing) {
            PoemEditor { body in
                draft.poemIDs.append(works.create(body))
                createdPoem = true
            }
        }
        .fullScreenCover(isPresented: $choosing) {
            PoemPicker(candidates: candidates) { ids in
                draft.poemIDs.append(contentsOf: ids)
                choosing = false
            }
        }
    }
}

private struct PoemPicker: View {
    let candidates: [Poem]
    let add: ([Poem.ID]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selection: [Poem.ID] = []

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(candidates) { poem in
                        let index = selection.firstIndex(of: poem.id)
                        Button {
                            if let index {
                                selection.remove(at: index)
                            } else {
                                selection.append(poem.id)
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Circle()
                                    .strokeBorder(index == nil ? Ink.secondary : Ink.primary, lineWidth: 1)
                                    .frame(width: 21, height: 21)
                                    .overlay {
                                        if let index {
                                            Text(String(index + 1))
                                                .font(Typography.note)
                                                .tracking(0)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.5)
                                        }
                                    }
                                    .frame(width: ControlLayout.target)
                                HorizontalPoem(parts: poem.body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 20)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel(poem.body.map(\.text).joined())
                        .accessibilityValue(index.map { "\($0 + 1)番目" } ?? "未選択")
                        .accessibilityAddTraits(index == nil ? [] : .isSelected)
                    }
                }
                .buttonStyle(ActionStyle())
                .frame(maxWidth: 544)
                .padding(.horizontal, 12)
                .padding(.top, 24)
            }
            SequenceBar(title: "選歌", close: { dismiss() }, action: "追加", enabled: !selection.isEmpty) {
                add(selection)
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

private struct SequenceBar: View {
    let title: String
    let close: () -> Void
    let action: String
    let enabled: Bool
    let perform: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: close) { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer()
            Button(action, action: perform)
                .buttonStyle(ActionStyle(.emphasized))
                .disabled(!enabled)
        }
        .actionBar(title: title)
        .padding(.bottom, 8)
    }
}

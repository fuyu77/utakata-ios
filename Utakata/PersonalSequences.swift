import SwiftUI

struct PersonalSequences: View {
    @Binding var isPresented: Bool
    @Environment(PersonalWorks.self) private var works
    @State private var selected: PoemSequence.ID?

    var body: some View {
        Group {
            if works.sequences.isEmpty {
                Button("連作を作る") { isPresented = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(works.sequences) { sequence in
                            Button {
                                selected = sequence.id
                                isPresented = true
                            } label: {
                                Text(sequence.title)
                                    .font(.custom(Typography.mincho, size: Typography.textSize))
                                    .multilineTextAlignment(.leading)
                                    .lineSpacing(6)
                                    .padding(.vertical, 16)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                            }
                        }
                    }
                    .buttonStyle(ActionStyle())
                    .frame(maxWidth: 520)
                    .padding(.horizontal, 28)
                    .padding(.top, 24)
                    .padding(.bottom, ControlLayout.barHeight + 24)
                }
            }
        }
        .fullScreenCover(isPresented: $isPresented, onDismiss: { selected = nil }) {
            if let selected {
                SequenceDetail(id: selected) {
                    isPresented = false
                    works.sequences.removeAll { $0.id == selected }
                }
            } else {
                SequenceEditor { sequence in
                    works.sequences.insert(sequence, at: 0)
                    selected = sequence.id
                }
            }
        }
    }
}

private struct SequenceDetail: View {
    let id: PoemSequence.ID
    let delete: () -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmingDeletion = false

    var body: some View {
        if let sequence = works.sequences.first(where: { $0.id == id }) {
            ZStack(alignment: .bottom) {
                let edit = { editing = true }
                PersonalPaper(poems: works.poems(in: sequence), title: .init(text: sequence.title, edit: edit))
                WorkDetailBar(type: .sequence, delete: { confirmingDeletion = true }, edit: edit)
            }
            .accessibilityAction(.escape) { dismiss() }
            .confirmationModal("この連作を削除しますか？",
                               message: sequence.poemIDs.isEmpty ? nil : "連作に含まれる短歌は削除されません。",
                               isPresented: $confirmingDeletion,
                               confirm: "削除する", role: .destructive, action: delete)
            .fullScreenCover(isPresented: $editing) {
                SequenceEditor(original: sequence) { updated in
                    if let index = works.sequences.firstIndex(where: { $0.id == id }) {
                        works.sequences[index] = updated
                    }
                    editing = false
                }
            }
        }
    }
}

struct LabeledTextField: View {
    let label: String
    @Binding var text: String
    @FocusState.Binding var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(Typography.note)
                .foregroundStyle(Ink.secondary)
                .accessibilityHidden(true)
            TextField(label, text: $text, prompt: Text(""), axis: .vertical)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit { focused = false }
                .onChange(of: text) { old, value in
                    guard value.contains(where: \.isNewline) else { return }
                    let normalized = value.filter { !$0.isNewline }
                    text = normalized
                    // 改行キーが文字入力として届く場合も入力を完了する。
                    if normalized == old { focused = false }
                }
                .font(.custom(Typography.mincho, size: Typography.textSize))
                .foregroundStyle(Ink.primary)
                .padding(.bottom, 2)
                .overlay(alignment: .bottom) { Divider() }
        }
    }
}

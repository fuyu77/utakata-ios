import SwiftUI

private struct PoemSequence: Identifiable {
    let id = UUID()
    var title: String
}

struct PersonalSequences: View {
    @Binding var isPresented: Bool
    @State private var sequences: [PoemSequence] = []
    @State private var selected: PoemSequence?

    var body: some View {
        Group {
            if sequences.isEmpty {
                Button("連作を作る") { isPresented = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(sequences) { sequence in
                            Button {
                                selected = sequence
                                isPresented = true
                            } label: {
                                Text(sequence.title)
                                    .font(.custom(Typography.mincho, size: CGFloat(Typography.textSize)))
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
            if let sequence = selected {
                SequenceDetail(sequence: sequence) { updated in
                    guard let index = sequences.firstIndex(where: { $0.id == updated.id }) else { return }
                    sequences[index] = updated
                } delete: {
                    isPresented = false
                    sequences.removeAll { $0.id == sequence.id }
                }
            } else {
                SequenceEditor { title in
                    let sequence = PoemSequence(title: title)
                    sequences.insert(sequence, at: 0)
                    selected = sequence
                }
            }
        }
    }
}

private struct SequenceDetail: View {
    @State var sequence: PoemSequence
    let save: (PoemSequence) -> Void
    let delete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmingDeletion = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Paper(verses: [], liked: .constant([]), onReading: { _ in }, title: sequence.title)
            WorkDetailBar(type: .sequence, delete: { confirmingDeletion = true }, edit: { editing = true })
        }
        .accessibilityAction(.escape) { dismiss() }
        .confirmationModal("この連作を削除しますか？", message: "連作に含まれる短歌は削除されません。",
                           isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive, action: delete)
        .fullScreenCover(isPresented: $editing) {
            SequenceEditor(original: sequence.title) { title in
                sequence.title = title
                save(sequence)
                editing = false
            }
        }
    }
}

private struct SequenceEditor: View {
    let original: String
    let save: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var confirmingDiscard = false
    @FocusState private var focused: Bool

    init(original: String = "", save: @escaping (String) -> Void) {
        self.original = original
        self.save = save
        _title = State(initialValue: original)
    }

    private var trimmed: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func close() {
        if trimmed == original {
            dismiss()
        } else {
            focused = false
            confirmingDiscard = true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LabeledTextField(label: "タイトル", text: $title)
                    .focused($focused)
                    .frame(maxWidth: 520)
                    .padding(.horizontal, 24)
                    .padding(.top, 44)
            }
            HStack(spacing: 0) {
                Button(action: close) { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
                Button("保存") { save(trimmed) }
                    .buttonStyle(ActionStyle(.emphasized))
                    .disabled(trimmed.isEmpty)
            }
            .actionBar(title: WorkType.sequence.rawValue)
            .padding(.bottom, 8)
        }
        .tint(.primary)
        .onAppear { focused = true }
        .accessibilityAction(.escape, close)
        .confirmationModal("変更を破棄しますか？", isPresented: $confirmingDiscard,
                           confirm: "破棄する", role: .destructive, action: { dismiss() }) {
            focused = true
        }
    }
}

struct LabeledTextField: View {
    let label: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(Typography.note)
                .foregroundStyle(Ink.secondary)
                .accessibilityHidden(true)
            TextField(label, text: $text, prompt: Text(""), axis: .vertical)
                .font(.custom(Typography.mincho, size: CGFloat(Typography.textSize)))
                .foregroundStyle(Ink.primary)
                .padding(.bottom, 2)
                .overlay(alignment: .bottom) { Divider() }
        }
    }
}

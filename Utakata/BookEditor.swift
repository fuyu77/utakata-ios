import SwiftUI

struct BookEditor: View {
    var original: Book?
    let save: (Book) -> Void
    @Environment(PersonalWorks.self) private var works
    @State private var choosing = false
    @State private var writing: Prose?
    @State private var confirmingDeletion = false
    @State private var deleteProse: (() -> Void)?

    var body: some View {
        WorkEditor(title: "歌集", label: "書名", original: original,
                   empty: Book(title: ""), save: save) { $draft, scroll in
            let candidates = works.newestSequencesFirst.filter { !draft.entries.contains(.sequence($0.id)) }
            HStack(spacing: ControlLayout.barActionSpacing) {
                Button("連作を選ぶ") {
                    scroll.dismissKeyboard()
                    choosing = true
                }
                .disabled(candidates.isEmpty)
                Button("文章を書く") {
                    scroll.dismissKeyboard()
                    writing = Prose()
                }
            }
            .buttonStyle(ActionStyle(.emphasized))
            .fullScreenCover(item: $writing) { prose in
                let index = draft.entries.firstIndex { $0.id == prose.id }
                ProseEditor(original: prose, isNew: index == nil) { updated in
                    if let index { draft.entries[index] = .prose(updated) }
                    else { draft.entries.append(.prose(updated)) }
                    writing = nil
                }
            }
            .fullScreenCover(isPresented: $choosing) {
                OrderedPicker(title: "連作を選ぶ", label: { "\($0.title)、\($0.poemIDs.count)首" },
                              row: { SequenceLabel(sequence: $0) }, candidates: candidates) { ids in
                    draft.entries.append(contentsOf: ids.map(BookEntry.sequence))
                    choosing = false
                }
            }

            VStack(spacing: 0) {
                ForEach(draft.entries) { entry in
                    HStack(spacing: 4) {
                        switch entry {
                        case .sequence(let id):
                            if let sequence = works.sequence(id) {
                                Button {
                                    scroll.dismissKeyboard()
                                    draft.entries.removeAll { $0 == entry }
                                } label: {
                                    Image(systemName: "minus.circle").font(.system(size: 16, weight: .light))
                                }
                                .buttonStyle(ActionStyle())
                                .accessibilityLabel("歌集から外す")
                                .accessibilityValue(sequence.title)
                                SequenceLabel(sequence: sequence)
                            }
                        case .prose(let prose):
                            Button {
                                scroll.dismissKeyboard()
                                deleteProse = { draft.entries.removeAll { $0.id == prose.id } }
                                confirmingDeletion = true
                            } label: { BarIcon.trash }
                            .buttonStyle(ActionStyle())
                            .accessibilityLabel("文章を削除")
                            .accessibilityValue(prose.label)

                            Button {
                                scroll.dismissKeyboard()
                                writing = prose
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    if !prose.title.isEmpty {
                                        Text(prose.title)
                                            .font(.custom(Typography.mincho, size: Typography.textSize))
                                    }
                                    Text(prose.text.trimmingCharacters(in: .whitespacesAndNewlines))
                                        .lineLimit(3)
                                        .lineSpacing(4)
                                        .foregroundStyle(Ink.secondary)
                                }
                                .multilineTextAlignment(.leading)
                                .secondaryActionLabel()
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .buttonStyle(ActionStyle())
                            .accessibilityHint("文章を編集")
                        }
                    }
                    .padding(.vertical, 20)
                }
            }
        }
        .confirmationModal("この文章を削除しますか？", isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive) {
            deleteProse?()
            deleteProse = nil
        } onCancel: {
            deleteProse = nil
        }
    }
}

private struct SequenceLabel: View {
    let sequence: PoemSequence

    var body: some View {
        HStack {
            Text(sequence.title)
                .font(.custom(Typography.mincho, size: Typography.textSize))
                .multilineTextAlignment(.leading)
                .lineSpacing(6)
            Text("\(sequence.poemIDs.count)首")
                .font(Typography.note)
                .foregroundStyle(Ink.secondary)
                .fixedSize()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

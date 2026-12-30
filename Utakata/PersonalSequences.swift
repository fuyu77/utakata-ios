import SwiftUI

struct PersonalSequences: View {
    @Binding var isPresented: Bool
    @Environment(PersonalWorks.self) private var works
    @State private var selected: PoemSequence.ID?

    var body: some View {
        WorkList(works: works.sequences, createLabel: WorkType.sequence.createLabel,
                 isPresented: $isPresented, selected: $selected)
            .fullScreenCover(isPresented: $isPresented, onDismiss: { selected = nil }) { [selected] in
                if let selected {
                    SequenceDetail(id: selected) {
                        isPresented = false
                        works.deleteSequence(selected)
                    }
                } else {
                    SequenceEditor { draft in
                        var sequence = draft
                        sequence.createdAt = .now
                        works.sequences.insert(sequence, at: 0)
                        self.selected = sequence.id
                    }
                }
            }
    }
}

struct SequenceDetail: View {
    let id: PoemSequence.ID
    let delete: () -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmingDeletion = false
    @State private var minimized = false

    private func deletionMessage(_ sequence: PoemSequence) -> String? {
        var messages: [String] = []
        if works.books.contains(where: { $0.entries.contains(.sequence(id)) }) {
            messages.append("収録しているすべての歌集から外れます。")
        }
        if !sequence.poemIDs.isEmpty { messages.append("連作に含まれる短歌は削除されません。") }
        return messages.isEmpty ? nil : messages.joined(separator: "\n")
    }

    var body: some View {
        if let sequence = works.sequence(id) {
            ZStack(alignment: .bottom) {
                let edit = { editing = true }
                PersonalPaper(poems: works.poems(in: sequence), title: .init(text: sequence.title, edit: edit)) { reading in
                    minimized = reading
                }
                WorkDetailBar(type: .sequence, compact: $minimized,
                              delete: { confirmingDeletion = true }, edit: edit)
            }
            .accessibilityAction(.escape) { dismiss() }
            .confirmationModal("この連作を削除しますか？",
                               message: deletionMessage(sequence),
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

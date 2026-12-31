import SwiftUI

struct SequenceDetail: View {
    let id: PoemSequence.ID
    let start: PoemLocation?
    let delete: () -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(WorkHistory.self) private var history
    @State private var editing = false
    @State private var confirmingDeletion = false
    @State private var minimized = false

    private func deletionMessage(_ sequence: PoemSequence) -> String? {
        var messages: [String] = []
        if works.books.contains(where: { $0.entries.contains(.sequence(id)) }) {
            messages.append("収録先の歌集からも外れます。")
        }
        if !sequence.poemIDs.isEmpty { messages.append("短歌は削除されません。") }
        return messages.isEmpty ? nil : messages.joined(separator: "\n")
    }

    var body: some View {
        if let sequence = works.sequence(id) {
            ZStack(alignment: .bottom) {
                let edit = { editing = true }
                PersonalPaper(poems: works.poems(in: sequence),
                              title: .init(text: sequence.title, edit: edit), start: start) { reading in
                    minimized = reading
                }
                WorkDetailBar(type: .sequence, compact: $minimized,
                              delete: { confirmingDeletion = true }, edit: edit)
            }
            .accessibilityAction(.escape) { history.close() }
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

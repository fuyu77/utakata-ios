import SwiftUI

struct PoemDetail: View {
    @State var poem: Poem
    let inSequence: Bool
    let save: (Poem) -> Void
    let delete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var revising = false
    @State private var editing = false
    @State private var editingDate = false
    @State private var confirmingDeletion = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Button { editing = true } label: {
                        HorizontalPoem(parts: poem.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .accessibilityLabel(poem.body.map(\.text).joined())
                    .accessibilityHint("本文を編集")

                    creationDate

                    Button("推敲する") { revising = true }
                        .buttonStyle(ActionStyle(.emphasized))
                }
                .buttonStyle(ActionStyle())
                .frame(maxWidth: 520)
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 24)
            }

            WorkDetailBar(type: .poem, delete: { confirmingDeletion = true }, edit: { editing = true })
        }
        .accessibilityAction(.escape) { dismiss() }
        .confirmationModal("この短歌を削除しますか？",
                           message: inSequence ? "収録しているすべての連作からも外れます。" : nil,
                           isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive, action: delete)
        .sheet(isPresented: $editingDate) {
            DateTimeEditor(label: "作成日時", date: poem.createdAt) { date in
                poem.createdAt = date
                save(poem)
            }
        }
        .fullScreenCover(isPresented: $revising) {
            PoemRevision(poem: poem) { updated in
                poem = updated
                save(updated)
            }
        }
        .fullScreenCover(isPresented: $editing) {
            PoemEditor(parts: poem.body) { body in
                poem.body = body
                save(poem)
            }
        }
    }

    private var creationDate: some View {
        let timestamp = Text(poem.createdAt, format: .dateTime.year().month().day().hour().minute())
        let title = Text("作成日時").font(Typography.note).foregroundStyle(Ink.secondary)
        let value = timestamp.tracking(0).secondaryActionLabel()

        return Button { editingDate = true } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    title
                    value
                }
                VStack(alignment: .leading, spacing: 8) {
                    title
                    value
                }
            }
        }
        .accessibilityLabel("作成日時")
        .accessibilityValue(timestamp)
        .accessibilityHint("作成日時を編集")
    }
}

import SwiftUI

struct PoemDetail: View {
    let poem: Poem
    let delete: () -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(WorkHistory.self) private var history
    @State private var revising = false
    @State private var editing = false
    @State private var editingDate = false
    @State private var confirmingDeletion = false

    var body: some View {
        let inclusions = works.inclusions(of: poem.id)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Button { editing = true } label: {
                        HorizontalPoem(parts: poem.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .accessibilityLabel(poem.body.map(\.text).joined())
                    .accessibilityHint("本文を編集")

                    DateTimeField(label: "作成日時", date: poem.createdAt) { editingDate = true }

                    Button("推敲する") { revising = true }
                        .buttonStyle(ActionStyle(.emphasized))

                    if !inclusions.isEmpty {
                        PoemInclusions(poemID: poem.id, inclusions: inclusions)
                            .padding(.top, 16)
                    }
                }
                .buttonStyle(ActionStyle())
                .frame(maxWidth: 520)
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 24)
            }

            WorkDetailBar(type: .poem, delete: { confirmingDeletion = true }, edit: { editing = true })
        }
        .accessibilityAction(.escape) { history.close() }
        .confirmationModal("この短歌を削除しますか？",
                           message: inclusions.isEmpty ? nil : "収録先の連作からも外れます。",
                           isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive, action: delete)
        .sheet(isPresented: $editingDate) {
            DateTimeEditor(label: "作成日時", date: poem.createdAt, action: "保存") { date in
                var updated = poem
                updated.createdAt = date
                works.updatePoem(updated)
            }
        }
        .fullScreenCover(isPresented: $revising) {
            PoemRevision(poem: poem, save: works.updatePoem)
        }
        .fullScreenCover(isPresented: $editing) {
            PoemEditor(parts: poem.body) { body in
                var updated = poem
                updated.body = body
                works.updatePoem(updated)
            }
        }
    }
}

private struct PoemInclusions: View {
    let poemID: Poem.ID
    let inclusions: [PersonalWorks.Inclusion]
    @Environment(WorkHistory.self) private var history

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("収録先")
                .font(Typography.action)
                .tracking(2)
                .accessibilityAddTraits(.isHeader)
            ForEach(inclusions) { inclusion in
                let sequence = inclusion.sequence
                VStack(alignment: .leading, spacing: 0) {
                    row(.sequence, title: sequence.title) {
                        history.open(.sequence(sequence.id), at: .init(poemID: poemID))
                    }
                    ForEach(inclusion.books) { book in
                        row(.book, title: book.title) {
                            history.open(.book(book.id), at: .init(poemID: poemID, sequenceID: sequence.id))
                        }
                        .accessibilityLabel("歌集、\(book.title)、連作、\(sequence.title)に収録された短歌")
                        .padding(.leading, 28)
                    }
                }
            }
        }
    }

    private func row(_ type: WorkType, title: String, open: @escaping () -> Void) -> some View {
        Button(action: open) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(type.rawValue)
                    .font(Typography.note)
                    .foregroundStyle(Ink.secondary)
                    .fixedSize()
                Text(title)
                    .font(.custom(Typography.mincho, size: Typography.textSize))
                    .multilineTextAlignment(.leading)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: ControlLayout.target, alignment: .leading)
            .contentShape(Rectangle())
        }
    }
}

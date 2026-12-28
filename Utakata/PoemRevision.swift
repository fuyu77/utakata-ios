import SwiftUI

struct PoemRevision: View {
    @State var poem: Poem
    let save: (Poem) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selected: Poem.Draft?
    @State private var showingMenu = false
    @State private var confirmingDeletion = false
    @State private var editor: Editor?

    private enum Editor: Identifiable {
        case add
        case edit(Poem.Draft)

        var id: Poem.Draft.ID? {
            switch self {
            case .add: nil
            case .edit(let draft): draft.id
            }
        }
    }

    private var verses: [Verse] {
        poem.drafts.map {
            Verse(parts: $0.body, itemID: $0.id, isCurrent: $0.id == poem.current.id)
        }
    }

    // 本文が同じ案も、紙面上の位置で区別できるようにする。
    private var description: String {
        guard let selected, let index = poem.drafts.firstIndex(where: { $0.id == selected.id }) else { return "" }
        return "右から\(index + 1)案目　" + selected.body.map(\.text).joined()
    }

    var body: some View {
        Paper(verses: verses, liked: .constant([]), onReading: { _ in }, onOpenItem: { id in
            selected = poem.drafts.first { $0.id == id }
            showingMenu = selected != nil
        })
        .overlay(alignment: .bottom) {
            HStack(spacing: 0) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
                Button("案を追加") { editor = .add }
                    .buttonStyle(ActionStyle(.emphasized))
                    .disabled(!poem.canAddDraft)
            }
            .actionBar(title: "推敲")
        }
        .accessibilityAction(.escape) { dismiss() }
        .actionModal(selected?.id == poem.current.id ? "使用中の案" : "案の操作",
                     detail: description, isPresented: showingMenu, cancel: { showingMenu = false }) {
            if let selected {
                VStack(spacing: 0) {
                    Button("編集する") {
                        showingMenu = false
                        editor = .edit(selected)
                    }
                    Divider()
                    Button("この案にする") {
                        showingMenu = false
                        poem.useDraft(selected.id)
                        save(poem)
                    }
                    .disabled(selected.id == poem.current.id)
                    Divider()
                    Button("削除する", role: .destructive) {
                        showingMenu = false
                        confirmingDeletion = true
                    }
                    .disabled(selected.id == poem.current.id)
                }
            }
        }
        .confirmationModal("この案を削除しますか？", detail: description, isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive) {
            guard let selected else { return }
            poem.deleteDraft(selected.id)
            save(poem)
        }
        .fullScreenCover(item: $editor) { editor in
            switch editor {
            case .add:
                PoemEditor(parts: poem.body) { body in
                    poem.addDraft(body)
                    save(poem)
                }
            case .edit(let draft):
                PoemEditor(parts: draft.body) { body in
                    poem.editDraft(draft.id, body: body)
                    save(poem)
                }
            }
        }
    }
}

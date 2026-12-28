import SwiftUI

struct PoemRevision: View {
    private struct Draft: Identifiable {
        let id: Int
        let text: String
    }

    @Binding var poem: Poem
    @State private var edit: Draft?
    @State private var actions: Draft?
    @State private var deletion: Draft?
    @Environment(\.dismiss) private var dismiss

    private func draft(at index: Int) -> Draft? {
        guard poem.drafts.indices.contains(index) else { return nil }
        return Draft(id: index, text: poem.draftText(at: index))
    }

    private var verses: [Verse] {
        poem.drafts.enumerated().map { index, parts in
            Verse(parts: parts, draft: .init(index: index, inList: index == poem.bodyIndex))
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Paper(verses: verses, liked: .constant([]), bottomInset: 0, onReading: { _ in },
                  onEditDraft: { index in
                      edit = draft(at: index)
                  }, onDraftActions: { index in
                      actions = draft(at: index)
                  })
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
                .editingBar()
        }
        .background(Color.white.ignoresSafeArea())
        .tint(.primary)
        .environment(\.colorScheme, .light)
        .fullScreenCover(item: $edit) { draft in
            PoemEditor(parts: poem.drafts[draft.id], addDraft: poem.canAddDraft ? { poem.addDraft($0) } : nil) {
                poem.updateDraft(at: draft.id, with: $0)
            }
        }
        .confirmationDialog("案の操作", isPresented: .init(
            get: { actions != nil }, set: { if !$0 { actions = nil } }
        ), titleVisibility: .hidden, presenting: actions) { draft in
            Button("この案を直す") { edit = draft }
            if draft.id != poem.bodyIndex {
                Button("この案を使う") { poem.useDraft(at: draft.id) }
                Button("削除", role: .destructive) { deletion = draft }
            }
            Button("キャンセル", role: .cancel) {}
        } message: { draft in
            Text(draft.text)
        }
        .alert("この案を削除しますか？", isPresented: .init(
            get: { deletion != nil }, set: { if !$0 { deletion = nil } }
        ), presenting: deletion) { draft in
            Button("削除", role: .destructive) { poem.removeDraft(at: draft.id) }
            Button("キャンセル", role: .cancel) {}
        } message: { draft in
            Text(draft.text)
        }
    }
}

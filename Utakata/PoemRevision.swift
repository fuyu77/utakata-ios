import SwiftUI

struct PoemRevision: View {
    private enum Edit: Identifiable {
        case update, copy
        var id: Self { self }
    }

    @Binding var poem: Poem
    @State private var selection: Int
    @State private var edit: Edit?
    @State private var confirmingDeletion = false
    @Environment(\.dismiss) private var dismiss

    init(poem: Binding<Poem>) {
        _poem = poem
        _selection = State(initialValue: poem.wrappedValue.bodyIndex)
    }

    private var verses: [Verse] {
        poem.drafts.enumerated().map { index, parts in
            Verse(parts: parts, draft: .init(index: index, inList: index == poem.bodyIndex,
                                             isSelected: index == selection))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Paper(verses: verses, liked: .constant([]), bottomInset: 0, onReading: { _ in },
                  onSelectDraft: { index in
                      if poem.drafts.indices.contains(index) { selection = index }
                  })
            controls
        }
        .background(Color.white.ignoresSafeArea())
        .tint(.primary)
        .environment(\.colorScheme, .light)
        .fullScreenCover(item: $edit) { action in
            PoemEditor(parts: poem.drafts[selection]) { parts in
                switch action {
                case .update:
                    poem.updateDraft(at: selection, with: parts)
                case .copy:
                    poem.addDraft(parts)
                    selection = poem.drafts.count - 1
                }
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer(minLength: 0)
            Button("直す") { edit = .update }
            if poem.canAddDraft {
                Divider().frame(height: 16).padding(.horizontal, 20)
                Button("別案を作る") { edit = .copy }
            }
            Spacer(minLength: 0)
            // メニューの有無で中央の操作を動かさない。
            if selection == poem.bodyIndex {
                Color.clear.frame(width: 44, height: 44)
            } else {
                draftMenu
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .editingBar()
    }

    private var draftMenu: some View {
        Menu {
            Button("一覧に表示する", systemImage: "list.bullet") {
                poem.useDraft(at: selection)
            }
            Button("別案を削除", systemImage: "trash", role: .destructive) {
                confirmingDeletion = true
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 18))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("推敲案の操作")
        .confirmationDialog("この別案を削除しますか？", isPresented: $confirmingDeletion, titleVisibility: .visible) {
            Button("削除", role: .destructive) {
                poem.removeDraft(at: selection)
                selection = poem.bodyIndex
            }
            Button("キャンセル", role: .cancel) {}
        }
    }
}

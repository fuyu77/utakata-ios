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
            Verse(parts: parts, draft: .init(index: index, isBody: index == poem.bodyIndex,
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
        .tint(.primary)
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
            Button("編集") { edit = .update }
            Spacer(minLength: 0)
            Button("別案を作る") { edit = .copy }
                .disabled(!poem.canAddDraft)
            Spacer(minLength: 0)
            Button {
                confirmingDeletion = true
            } label: {
                Image(systemName: "trash").font(.system(size: 17, weight: .light))
            }
            .accessibilityLabel("別案を削除")
            .disabled(selection == poem.bodyIndex)
            .confirmationDialog("この別案を削除しますか？", isPresented: $confirmingDeletion, titleVisibility: .visible) {
                Button("削除", role: .destructive) {
                    poem.removeDraft(at: selection)
                    selection = poem.bodyIndex
                }
                Button("キャンセル", role: .cancel) {}
            }
            Spacer(minLength: 0)
            Button("この案を使う") { poem.useDraft(at: selection) }
                .buttonStyle(GlassActionButtonStyle())
                .disabled(selection == poem.bodyIndex)
                .padding(.trailing, 5)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .editingBar()
    }
}

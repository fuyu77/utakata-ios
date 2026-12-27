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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var picker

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
            if poem.drafts.count == 1 {
                Text("元の歌を残して、最大\(Poem.draftLimit)案を読み比べられます")
                    .font(.custom("HiraMinProN-W3", size: 14))
                    .foregroundStyle(Color(white: 0.37))
                    .frame(height: 44)
            } else {
                draftPicker
            }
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

    private var draftPicker: some View {
        HStack(spacing: 0) {
            ForEach(poem.drafts.indices.reversed(), id: \.self) { index in
                let selected = index == selection
                let inList = index == poem.bodyIndex
                Button {
                    selection = index
                } label: {
                    ZStack {
                        if selected {
                            Circle().strokeBorder(Color(white: 0.32), lineWidth: 0.8)
                                .frame(width: 30, height: 30)
                                .matchedGeometryEffect(id: "selection", in: picker)
                        }
                        if inList {
                            Image(systemName: "bookmark.fill")
                                .font(.system(size: 13))
                        } else {
                            Circle().frame(width: 5, height: 5)
                        }
                    }
                    .foregroundStyle(selected ? Color.primary : Color(white: inList ? 0.38 : 0.72))
                    .frame(maxWidth: Paper.draftWidth, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("推敲案\(index + 1)")
                .accessibilityValue(inList ? "一覧に表示中" : "")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, Paper.draftInset)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: selection)
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer(minLength: 0)
            Button(poem.drafts.count == 1 ? "この歌を直す" : "この案を直す") { edit = .update }
            if poem.canAddDraft {
                Divider().frame(height: 16).padding(.horizontal, 20)
                Button("推敲案を作る") { edit = .copy }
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
            Button("この案を短歌一覧に表示", systemImage: "bookmark.fill") {
                poem.useDraft(at: selection)
            }
            Button("この案を削除", systemImage: "trash", role: .destructive) {
                confirmingDeletion = true
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 18))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("推敲案の操作")
        .confirmationDialog("この推敲案を削除しますか？", isPresented: $confirmingDeletion, titleVisibility: .visible) {
            Button("削除", role: .destructive) {
                poem.removeDraft(at: selection)
                selection = poem.bodyIndex
            }
            Button("キャンセル", role: .cancel) {}
        }
    }
}

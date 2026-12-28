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
            draftPicker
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
            Button { edit = .copy } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .light))
                    .frame(width: Paper.draftInset, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("案を追加")
            .accessibilityHint("この案をもとに新しい案を作ります")
            .disabled(!poem.canAddDraft)
            .opacity(poem.canAddDraft ? 1 : 0)

            ForEach(poem.drafts.indices.reversed(), id: \.self) { index in
                let selected = index == selection
                let inList = index == poem.bodyIndex
                Button { selection = index } label: {
                    Text("\(index + 1)")
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .fontWeight(inList ? .bold : .regular)
                        .foregroundStyle(inList ? Color.primary : .secondary)
                        .frame(width: 30, height: 26)
                        .overlay(alignment: .bottom) {
                            if selected {
                                Rectangle().frame(height: 1)
                            }
                        }
                        .frame(maxWidth: Paper.draftWidth, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("案\(index + 1)")
                .accessibilityValue(inList ? "使用中" : "")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }

            Button { confirmingDeletion = true } label: {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .light))
                    .frame(width: Paper.draftInset, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("案を削除")
            .disabled(selection == poem.bodyIndex)
            .opacity(selection == poem.bodyIndex ? 0 : 1)
        }
        .buttonStyle(.plain)
        .confirmationDialog("この案を削除しますか？", isPresented: $confirmingDeletion, titleVisibility: .visible) {
            Button("削除", role: .destructive) {
                poem.removeDraft(at: selection)
                selection = poem.bodyIndex
            }
            Button("キャンセル", role: .cancel) {}
        }
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer(minLength: 0)
            Button("この案を直す") { edit = .update }
            Divider().frame(height: 16).padding(.horizontal, 20)
            Button("この案を使う") { poem.useDraft(at: selection) }
                .disabled(selection == poem.bodyIndex)
            Spacer(minLength: 0)
            Color.clear.frame(width: 44, height: 44)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .editingBar()
    }
}

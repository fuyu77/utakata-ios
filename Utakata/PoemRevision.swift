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
                Button {
                    selection = index
                } label: {
                    Text("\(index + 1)")
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .foregroundStyle(index == selection ? Color.primary : .secondary)
                        .overlay(alignment: .trailing) {
                            if index == poem.bodyIndex {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10))
                                    .offset(x: 14)
                            }
                        }
                        .frame(width: 30, height: 26)
                        .overlay(alignment: .bottom) {
                            if index == selection {
                                Rectangle().frame(height: 1)
                            }
                        }
                        .frame(maxWidth: Paper.draftWidth, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("推敲案\(index + 1)")
                .accessibilityValue(index == poem.bodyIndex ? "一覧に表示中" : "")
                .accessibilityAddTraits(index == selection ? .isSelected : [])
            }
        }
        .padding(.horizontal, Paper.draftInset)
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer(minLength: 0)
            Button("編集") { edit = .update }
            Spacer(minLength: 0)
            Button("推敲案を作る") { edit = .copy }
                .buttonStyle(GlassActionButtonStyle())
                .disabled(!poem.canAddDraft)
            if poem.drafts.count > 1 {
                Spacer(minLength: 0)
                Button {
                    confirmingDeletion = true
                } label: {
                    Image(systemName: "trash").font(.system(size: 17, weight: .light))
                }
                .accessibilityLabel("推敲案を削除")
                .disabled(selection == poem.bodyIndex)
                .confirmationDialog("この推敲案を削除しますか？", isPresented: $confirmingDeletion, titleVisibility: .visible) {
                    Button("削除", role: .destructive) {
                        poem.removeDraft(at: selection)
                        selection = poem.bodyIndex
                    }
                    Button("キャンセル", role: .cancel) {}
                }
                Spacer(minLength: 0)
                Button("一覧に反映") { poem.useDraft(at: selection) }
                    .disabled(selection == poem.bodyIndex)
                    .padding(.trailing, 5)
            } else {
                Spacer(minLength: 0)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .editingBar()
    }
}

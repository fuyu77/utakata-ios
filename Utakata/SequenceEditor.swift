import SwiftUI

struct SequenceEditor: View {
    var original: PoemSequence?
    let save: (PoemSequence) -> Void
    @Environment(PersonalWorks.self) private var works
    @State private var createdPoem = false
    @State private var choosing = false
    @State private var composing = false

    var body: some View {
        WorkEditor(title: "連作", label: "タイトル", original: original,
                   empty: PoemSequence(title: ""),
                   discardMessage: createdPoem ? "作成した短歌は削除されません。" : nil,
                   save: save) { $draft, scroll in
            let candidates = works.newestPoemsFirst.filter { !draft.poemIDs.contains($0.id) }
            HStack(spacing: ControlLayout.barActionSpacing) {
                Button("短歌を選ぶ") {
                    scroll.dismissKeyboard()
                    choosing = true
                }
                .disabled(candidates.isEmpty)
                Button("短歌を作る") {
                    scroll.dismissKeyboard()
                    composing = true
                }
            }
            .buttonStyle(ActionStyle(.emphasized))

            SequencePoems(poems: works.poems(in: draft), ids: $draft.poemIDs,
                          position: scroll.$position, geometry: scroll.$geometry,
                          viewport: scroll.viewport, dismissKeyboard: scroll.dismissKeyboard)
            .fullScreenCover(isPresented: $composing) {
                PoemEditor { body in
                    draft.poemIDs.append(works.create(body))
                    createdPoem = true
                }
            }
            .fullScreenCover(isPresented: $choosing) {
                PoemPicker(candidates: candidates) { ids in
                    draft.poemIDs.append(contentsOf: ids)
                    choosing = false
                }
            }
        }
    }
}

private struct PoemPicker: View {
    let candidates: [Poem]
    let add: ([Poem.ID]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selection: [Poem.ID] = []

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(candidates) { poem in
                        let index = selection.firstIndex(of: poem.id)
                        Button {
                            if let index {
                                selection.remove(at: index)
                            } else {
                                selection.append(poem.id)
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Circle()
                                    .strokeBorder(index == nil ? Ink.secondary : Ink.primary, lineWidth: 1)
                                    .frame(width: 21, height: 21)
                                    .overlay {
                                        if let index {
                                            Text(String(index + 1))
                                                .font(Typography.note)
                                                .tracking(0)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.5)
                                        }
                                    }
                                    .frame(width: ControlLayout.target)
                                HorizontalPoem(parts: poem.body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 20)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel(poem.body.map(\.text).joined())
                        .accessibilityValue(index.map { "\($0 + 1)番目" } ?? "未選択")
                        .accessibilityAddTraits(index == nil ? [] : .isSelected)
                    }
                }
                .buttonStyle(ActionStyle())
                .frame(maxWidth: 544)
                .padding(.horizontal, 12)
                .padding(.top, 24)
            }
            EditorBar(title: "選歌", close: { dismiss() }, action: "追加", enabled: !selection.isEmpty) {
                add(selection)
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

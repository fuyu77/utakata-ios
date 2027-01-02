import SwiftUI

struct SequenceEditor: View {
    var original: PoemSequence?
    let save: (PoemSequence) -> Void
    @Environment(PersonalWorks.self) private var works
    @State private var createdPoem = false
    @State private var choosing = false
    @State private var composing = false

    var body: some View {
        WorkEditor(type: .sequence, label: "タイトル", original: original,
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

            SequencePoems(poems: works.poems(in: draft), ids: $draft.poemIDs, scroll: scroll)
            .fullScreenCover(isPresented: $composing) {
                PoemEditor { body in
                    draft.poemIDs.append(works.createPoem(body))
                    createdPoem = true
                }
            }
            .fullScreenCover(isPresented: $choosing) {
                OrderedPicker(title: WorkType.poem.selectTitle, label: { $0.body.map(\.text).joined() },
                              row: { HorizontalPoem(parts: $0.body) }, candidates: candidates) { ids in
                    draft.poemIDs.append(contentsOf: ids)
                    choosing = false
                }
            }
        }
    }
}

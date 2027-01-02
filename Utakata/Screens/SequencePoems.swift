import SwiftUI

struct SequencePoems: View {
    let poems: [Poem]
    @Binding var draft: PoemSequence
    let scroll: EditorScroll

    var body: some View {
        OrderedRows(items: poems, onMove: { draft.movePoem($0, by: $1) },
                    scroll: scroll, label: { $0.body.map(\.text).joined() }) { poem in
            Button {
                scroll.dismissKeyboard()
                draft.removePoem(poem.id)
            } label: {
                Image(systemName: "minus.circle").font(.system(size: 16, weight: .light))
            }
            .buttonStyle(ActionStyle())
            .accessibilityLabel("連作から外す")
            .accessibilityValue(poem.body.map(\.text).joined())

            HorizontalPoem(parts: poem.body)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

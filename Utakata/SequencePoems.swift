import SwiftUI

struct SequencePoems: View {
    let poems: [Poem]
    @Binding var ids: [Poem.ID]
    let scroll: EditorScroll

    var body: some View {
        let ordered = Binding(get: { poems }, set: { ids = $0.map(\.id) })
        OrderedRows(items: ordered, scroll: scroll, label: { $0.body.map(\.text).joined() }) { poem in
            Button {
                scroll.dismissKeyboard()
                ids.removeAll { $0 == poem.id }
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

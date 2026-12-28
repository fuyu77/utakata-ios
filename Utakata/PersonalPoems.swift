import SwiftUI

struct PersonalPoems: View {
    @State var poems: [Poem]
    @Binding var composing: Bool
    let onReading: (Bool) -> Void

    @State private var editing: Poem?

    var body: some View {
        Group {
            if poems.isEmpty {
                Button("短歌を作る") { composing = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Paper(verses: poems.map { Verse(parts: $0.body, poemID: $0.id) },
                      liked: .constant([]), bottomInset: ControlLayout.barHeight, onReading: onReading,
                      onEdit: { id in editing = poems.first { $0.id == id } })
            }
        }
        .fullScreenCover(isPresented: $composing) {
            PoemEditor { poems.insert(Poem(body: $0), at: 0) }
        }
        .fullScreenCover(item: $editing) { poem in
            PoemEditor(poem: poem) { body in
                guard let index = poems.firstIndex(where: { $0.id == poem.id }) else { return }
                poems[index].body = body
            }
        }
    }
}

#Preview("短歌がないとき") {
    @Previewable @State var composing = false
    PersonalPoems(poems: [], composing: $composing) { _ in }
}

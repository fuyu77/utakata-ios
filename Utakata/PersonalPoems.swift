import SwiftUI

struct PersonalPoems: View {
    @Environment(PersonalWorks.self) private var works
    @Binding var composing: Bool
    let onReading: (Bool) -> Void

    var body: some View {
        let poems = works.newestFirst
        Group {
            if poems.isEmpty {
                Button("短歌を作る") { composing = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear { onReading(false) }
            } else {
                PersonalPaper(poems: poems, onReading: onReading)
            }
        }
        .fullScreenCover(isPresented: $composing) {
            PoemEditor { works.create($0) }
        }
    }
}

struct PersonalPaper: View {
    let poems: [Poem]
    var title: Paper.Title?
    var onReading: (Bool) -> Void = { _ in }
    @Environment(PersonalWorks.self) private var works
    @State private var selected: Poem?

    var body: some View {
        Paper(verses: poems.map { Verse(parts: $0.body, itemID: $0.id) },
              liked: .constant([]), onReading: onReading, title: title,
              selectedPoemID: selected?.id,
              onOpenItem: { id in selected = poems.first { $0.id == id } })
            .fullScreenCover(item: $selected) { poem in
                PoemDetail(poem: poem, inSequence: works.containsInSequence(poem.id), save: works.update) {
                    selected = nil
                    works.delete(poem)
                }
            }
    }
}

#Preview("短歌がないとき") {
    @Previewable @State var composing = false
    PersonalPoems(composing: $composing) { _ in }
        .environment(PersonalWorks(poems: []))
}

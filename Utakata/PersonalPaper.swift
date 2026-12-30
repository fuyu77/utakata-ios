import SwiftUI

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

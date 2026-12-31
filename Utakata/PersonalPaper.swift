import SwiftUI

struct PersonalPaper: View {
    let poems: [Poem]
    var title: Paper.Title?
    var start: PoemLocation?
    var onReading: (Bool) -> Void = { _ in }
    @Environment(WorkHistory.self) private var history

    private var selectedPoemID: Poem.ID? {
        guard case .poem(let id) = history.visits.first?.work else { return nil }
        return id
    }

    var body: some View {
        Paper(verses: poems.map { Verse(parts: $0.body, itemID: $0.id) },
              liked: .constant([]), onReading: onReading, title: title, start: start,
              selectedPoemID: selectedPoemID,
              onOpenItem: { history.open(.poem($0)) })
    }
}

import SwiftUI

enum PublishedEntry {
    case sequence(String, [[Poem.Part]], id: UUID = UUID())
    case prose(Prose)

    var section: BookSection {
        switch self {
        case .sequence(let title, let poems, let id):
            let verses = poems.map { Verse(parts: $0) }
            return BookSection(id: id, content: .sequence(title: title, verses: verses, canOpen: false))
        case .prose(let prose):
            return BookSection(id: prose.id, content: .prose(prose))
        }
    }
}

struct SharedBookDetail: View {
    let book: PublishedWork<[PublishedEntry]>
    @Binding var liked: Set<Int>
    @State private var navigation = BookNavigation()

    var body: some View {
        let sections = book.content.map(\.section)
        SharedDetail(type: .collection, publication: book.publication, liked: $liked, contents: navigation.openContents) { reading in
            Paper(verses: [], liked: .constant([]), onReading: reading,
                  title: .init(text: book.title, isBook: true, authorName: book.publication.author.name),
                  bookHTML: sections.map(\.html).joined(), navigation: navigation)
        }
        .bookContents(title: book.title, sections: sections, navigation: navigation)
    }
}

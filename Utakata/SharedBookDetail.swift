import SwiftUI

private extension PublishedEntry {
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
    let showsAuthor: Bool
    @State private var navigation = BookNavigation()

    var body: some View {
        let sections = book.content.map(\.section)
        SharedDetail(type: .collection, publication: book.publication, showsAuthor: showsAuthor,
                     contents: navigation.openContents) { reading in
            Paper(verses: [], liked: .constant([]), onReading: reading,
                  title: .init(text: book.title, isBook: true, authorName: book.publication.author.name),
                  bookHTML: sections.map(\.html).joined(), navigation: navigation)
        }
        .bookContents(title: book.title, sections: sections, navigation: navigation)
    }
}

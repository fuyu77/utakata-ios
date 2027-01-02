import SwiftUI

struct SharedBookDetail: View {
    let book: PublishedBook
    let showsAuthor: Bool
    @State private var navigation = BookNavigation()

    var body: some View {
        let sections = book.entries.map(BookSection.init)
        SharedDetail(type: .book, publication: book.publication, showsAuthor: showsAuthor,
                     contents: navigation.openContents) { reading in
            Paper(verses: [], onReading: reading,
                  title: .init(text: book.title, isBook: true, authorName: book.publication.author.name),
                  bookHTML: sections.map(\.html).joined(), navigation: navigation)
        }
        .bookContents(title: book.title, sections: sections, navigation: navigation)
    }
}

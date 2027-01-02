import SwiftUI

struct SharedSequenceDetail: View {
    let sequence: PublishedSequence
    let showsAuthor: Bool

    var body: some View {
        SharedDetail(type: .sequence, publication: sequence.publication, showsAuthor: showsAuthor) { reading in
            Paper(verses: sequence.poems.map { Verse(parts: $0) },
                  onReading: reading, title: .init(text: sequence.title, authorName: sequence.publication.author.name))
        }
    }
}

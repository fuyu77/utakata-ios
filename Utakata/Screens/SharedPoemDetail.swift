import SwiftUI

struct SharedPoemDetail: View {
    let poem: PublishedPoem
    let showsAuthor: Bool

    var body: some View {
        SharedDetail(type: .poem, publication: poem.publication, showsAuthor: showsAuthor) { reading in
            Paper(verses: [Verse(parts: poem.parts)], onReading: reading, single: true)
        }
    }
}

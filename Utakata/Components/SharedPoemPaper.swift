import SwiftUI

struct SharedPoemPaper: View {
    let poems: [PublishedPoem]
    let onReading: (Bool) -> Void
    let onOpenPoem: (PublishedPoem) -> Void
    var onOpenAuthor: ((User) -> Void)?
    @Environment(SharedWorks.self) private var sharedWorks

    var body: some View {
        let verses = poems.map {
            Verse(parts: $0.parts, publication: $0.publication, showsAuthor: onOpenAuthor != nil)
        }
        let likes = Dictionary(uniqueKeysWithValues: poems.map {
            ($0.id, sharedWorks.likeState(for: $0.publication, in: .poem))
        })
        Paper(verses: verses, likes: likes,
              onLike: { sharedWorks.toggleLike($0, in: .poem) }, onReading: onReading,
              onOpenPoem: { id in
                  if let poem = poems.first(where: { $0.id == id }) { onOpenPoem(poem) }
              }, onOpenAuthor: onOpenAuthor)
    }
}

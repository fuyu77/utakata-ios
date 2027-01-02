import SwiftUI

struct SharedPoemPaper: View {
    let poems: [PublishedPoem]
    let onReading: (Bool) -> Void
    let onOpenPoem: (PublishedPoem) -> Void
    var onOpenAuthor: ((User) -> Void)?
    @Environment(Sharing.self) private var sharing

    var body: some View {
        let verses = poems.map {
            Verse(parts: $0.parts, publication: $0.publication, showsAuthor: onOpenAuthor != nil)
        }
        Paper(verses: verses, liked: sharing.likedPoemIDs,
              onLike: { sharing.toggleLike($0, in: .poem) }, onReading: onReading,
              onOpenPoem: { id in
                  if let poem = poems.first(where: { $0.id == id }) { onOpenPoem(poem) }
              }, onOpenAuthor: onOpenAuthor)
    }
}

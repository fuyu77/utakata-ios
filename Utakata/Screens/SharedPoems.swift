import SwiftUI

struct SharedPoems: View {
    let selection: Feed
    let onReading: (Bool) -> Void
    @Environment(SharedWorks.self) private var sharedWorks
    @State private var opened: PublishedPoem?
    @State private var author: User?

    var body: some View {
        FeedPages(selection: selection) { tab in
            let poems = sharedWorks.works(sharedWorks.poems, in: tab)
            if poems.isEmpty {
                Text("まだ短歌がありません").font(Typography.action).foregroundStyle(Ink.secondary)
            } else {
                SharedPoemPaper(poems: poems, onReading: { reading in
                    if selection == tab { onReading(reading) }
                }, onOpenPoem: { opened = $0 }, onOpenAuthor: { author = $0 })
            }
        }
        .fullScreenCover(item: $opened) { SharedPoemDetail(poem: $0, showsAuthor: true) }
        .fullScreenCover(item: $author) { Profile(user: $0) }
    }
}

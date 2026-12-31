import SwiftUI

struct PublishedWork<Content>: Identifiable {
    let publication: Publication
    let title: String
    let content: Content

    var id: Int { publication.id }
}

struct SharedWorkList<Content, Detail: View>: View {
    typealias Work = PublishedWork<Content>

    let selection: Feed
    let works: (Feed) -> [Work]
    @ViewBuilder let detail: (Work, Binding<Set<Int>>) -> Detail
    @State private var liked = Set<Int>()
    @State private var opened: Work?

    var body: some View {
        FeedPages(selection: selection) { tab in
            WorkRows(works: works(tab), open: { opened = $0 }) { work in
                VStack(alignment: .leading, spacing: 10) {
                    WorkTitle(title: work.title)
                    HStack(spacing: 12) {
                        AuthorLabel(author: work.publication.author)
                        Spacer(minLength: 0)
                        LikeCount(count: work.publication.likeCount(liked: liked.contains(work.id)))
                            .fixedSize()
                    }
                    .foregroundStyle(Ink.secondary)
                }
            }
        }
        .fullScreenCover(item: $opened) { work in
            detail(work, $liked)
        }
    }
}

private struct AuthorLabel: View {
    let author: User

    var body: some View {
        HStack(spacing: 8) {
            Image(author.avatar)
                .clipShape(RoundedRectangle(cornerRadius: 7))
                .accessibilityHidden(true)
            Text(author.name)
                .font(Typography.note)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

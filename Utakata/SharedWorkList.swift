import SwiftUI

struct SharedWorkList<Content, Detail: View>: View {
    typealias Work = PublishedWork<Content>

    let selection: Feed
    let type: WorkType
    let works: Publications<Work>
    @ViewBuilder let detail: (Work) -> Detail
    @Environment(Sharing.self) private var sharing
    @State private var opened: Work?

    var body: some View {
        FeedPages(selection: selection) { tab in
            let items = sharing.works(works, in: tab)
            if items.isEmpty {
                Text("まだ\(type.rawValue)がありません").font(Typography.action).foregroundStyle(Ink.secondary)
            } else {
                WorkRows(works: items, openedID: tab == selection ? opened?.id : nil, open: { opened = $0 }) { work in
                    VStack(alignment: .leading, spacing: 10) {
                        WorkTitle(title: work.title)
                        HStack(spacing: 12) {
                            AuthorLabel(author: work.publication.author)
                            Spacer(minLength: 0)
                            LikeCount(count: work.publication.likeCount(liked: sharing[likes: type].contains(work.id)))
                                .fixedSize()
                        }
                        .foregroundStyle(Ink.secondary)
                    }
                }
            }
        }
        .fullScreenCover(item: $opened) { work in
            detail(work)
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

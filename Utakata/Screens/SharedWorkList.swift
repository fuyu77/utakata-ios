import SwiftUI

struct SharedWorkList<Work: PublishedTitledWork, Detail: View>: View {

    let selection: Feed
    let type: WorkType
    let works: Publications<Work>
    @ViewBuilder let detail: (Work) -> Detail
    @Environment(SharedWorks.self) private var sharedWorks
    @State private var opened: Work?

    var body: some View {
        FeedPages(selection: selection) { tab in
            let items = sharedWorks.works(works, in: tab)
            if items.isEmpty {
                Text("まだ\(type.rawValue)がありません").font(Typography.action).foregroundStyle(Ink.secondary)
            } else {
                WorkRows(works: items, openedID: tab == selection ? opened?.id : nil, open: { opened = $0 }) { work in
                    VStack(alignment: .leading, spacing: 10) {
                        WorkTitle(title: work.title)
                        HStack(spacing: 12) {
                            AuthorLabel(author: work.publication.author)
                            Spacer(minLength: 0)
                            LikeCount(state: sharedWorks.likeState(for: work.publication, in: type))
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

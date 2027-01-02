import SwiftUI

struct Profile: View {
    let user: User
    @Environment(Sharing.self) private var sharing

    var body: some View {
        let poems = sharing.poems.by(user)
        let sequences = sharing.sequences.by(user)
        let books = sharing.books.by(user)
        ProfileScreen(title: "プロフィール") {
            ScrollView {
                VStack(alignment: .leading, spacing: 36) {
                    ProfileHeader(user: user)
                    VStack(spacing: 0) {
                        if poems.isEmpty && sequences.isEmpty && books.isEmpty {
                            Text("まだ作品がありません")
                                .font(Typography.action)
                                .foregroundStyle(Ink.secondary)
                        }
                        WorkListLink(type: .poem, count: poems.count) {
                            AuthorPoems(poems: poems)
                        }
                        WorkListLink(type: .sequence, count: sequences.count) {
                            AuthorWorks(type: .sequence, works: sequences) { SharedSequenceDetail(work: $0, showsAuthor: false) }
                        }
                        WorkListLink(type: .collection, count: books.count) {
                            AuthorWorks(type: .collection, works: books) { SharedBookDetail(book: $0, showsAuthor: false) }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .workListMargins()
            }
        }
    }
}

private struct ProfileHeader: View {
    let user: User

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                Image(user.avatar)
                    .resizable()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityHidden(true)
                Text(user.name)
                    .font(.custom(Typography.mincho, size: Typography.sequenceTitleSize))
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            .padding(.bottom, 16)
            if !user.bio.isEmpty {
                Text(verbatim: user.bio)
                    .font(Typography.action)
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            }
            if let x = user.x, let url = URL(string: "https://x.com/\(x)") {
                Link("X　@\(x) ↗", destination: url)
                    .buttonStyle(ActionStyle(.secondary))
            }
            FollowRow(user: user)
                .padding(.top, 8)
        }
        .foregroundStyle(Ink.primary)
    }
}

private struct FollowRow: View {
    let user: User
    @Environment(Sharing.self) private var sharing
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let following = sharing.following.contains(user.id)
        let followers = user.otherFollowers + (following ? 1 : 0)
        let counts = Group {
            Text("フォロー \(user.followingCount)")
            // 桁の増減で横並びと縦並びが切り替わらないようにする。
            ZStack(alignment: .leading) {
                Text("フォロワー \(user.otherFollowers + 1)").hidden()
                Text("フォロワー \(followers)")
            }
            .monospacedDigit()
        }
        .font(Typography.note)
        .foregroundStyle(Ink.secondary)

        let layout = textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) { counts }
                VStack(alignment: .leading, spacing: 6) { counts }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if user.id != sharing.viewerID {
                Button {
                    if following { sharing.following.remove(user.id) }
                    else { sharing.following.insert(user.id) }
                } label: {
                    ZStack {
                        Text("フォロー中").hidden()
                        Text(following ? "フォロー中" : "フォロー")
                    }
                    .contentTransition(.identity)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .frame(minHeight: 34)
                    .fixedSize()
                    .background {
                        Capsule().fill(Ink.primary.opacity(following ? 0.06 : 0))
                        GlassCapsule(role: following ? .selection : .action)
                    }
                }
                .buttonStyle(ActionStyle())
                .accessibilityAddTraits(following ? .isSelected : [])
                .accessibilityHint(following ? "フォローを解除します" : "フォローします")
            }
        }
    }
}

private struct WorkListLink<Destination: View>: View {
    let type: WorkType
    let count: Int
    @ViewBuilder let destination: () -> Destination
    @State private var presented = false
    @ScaledMetric private var itemSize: CGFloat = 20

    var body: some View {
        if count > 0 {
            Button { presented = true } label: {
                HStack(spacing: 10) {
                    Text(type.rawValue)
                        .font(.custom(Typography.mincho, fixedSize: itemSize))
                        .tracking(itemSize * 0.12)
                    Spacer()
                    Text(count.formatted()).font(Typography.secondaryAction)
                        .foregroundStyle(Ink.secondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13))
                        .foregroundStyle(Ink.secondary)
                }
                .frame(minHeight: max(ControlLayout.barHeight, itemSize * 2.8))
                .contentShape(Rectangle())
            }
            .buttonStyle(ActionStyle())
            .accessibilityLabel("\(type.rawValue)、\(count.formatted())")
            .accessibilityHint("\(type.listTitle)を開きます")
            .fullScreenCover(isPresented: $presented, content: destination)
        }
    }
}

private struct ProfileScreen<Content: View>: View {
    let title: String
    var compact: Binding<Bool> = .constant(false)
    @ViewBuilder let content: () -> Content
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .bottom) {
            content()
            CollapsibleBar(compact: compact) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
            } center: {
                BarTitle(title: title)
            } trailing: {
                EmptyView()
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

private struct AuthorPoems: View {
    let poems: [PublishedPoem]
    @Environment(Sharing.self) private var sharing
    @State private var opened: PublishedPoem?
    @State private var minimized = false

    var body: some View {
        @Bindable var sharing = sharing
        ProfileScreen(title: WorkType.poem.listTitle, compact: $minimized) {
            let verses = poems.map { Verse(parts: $0.parts, publication: $0.publication, showsAuthor: false) }
            Paper(verses: verses, liked: $sharing[likes: .poem], onReading: { minimized = $0 },
                  onOpenPoem: { id in opened = poems.first { $0.id == id } })
        }
        .fullScreenCover(item: $opened) { SharedPoemDetail(poem: $0, showsAuthor: false) }
    }
}

private struct AuthorWorks<Content, Detail: View>: View {
    typealias Work = PublishedWork<Content>
    let type: WorkType
    let works: [Work]
    @ViewBuilder let detail: (Work) -> Detail
    @Environment(Sharing.self) private var sharing
    @State private var opened: Work?

    var body: some View {
        ProfileScreen(title: type.listTitle) {
            WorkRows(works: works, open: { opened = $0 }) { work in
                HStack(spacing: 12) {
                    WorkTitle(title: work.title)
                    LikeCount(count: work.publication.likeCount(liked: sharing[likes: type].contains(work.id)))
                        .foregroundStyle(Ink.secondary)
                        .fixedSize()
                }
            }
        }
        .fullScreenCover(item: $opened, content: detail)
    }
}

#Preview("公開作品がないとき") {
    Profile(user: .mio)
        .environment(Sharing(poems: .init(works: []), sequences: .init(works: []),
                             books: .init(works: []), viewerID: User.tamaki.id, following: []))
}

import SwiftUI

struct LikeCount: View {
    let count: Int
    var selected: Bool?

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: selected == false ? "heart" : "heart.fill")
                .frame(width: 17)
                .opacity(selected == nil ? 0.72 : 1)
            // いいね後の桁数を確保し、ハートとバー中央の表示幅を保つ。
            ZStack(alignment: .leading) {
                if let selected {
                    Text(verbatim: String(selected ? count : count + 1)).hidden()
                }
                Text(verbatim: String(count))
            }
            .monospacedDigit()
        }
        .contentTransition(.identity)
        .font(.system(size: 14))
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("いいね")
        .accessibilityValue("\(count)件")
    }
}

private struct LikeButton: View {
    let type: WorkType
    let publication: Publication
    @Environment(Sharing.self) private var sharing

    var body: some View {
        let selected = sharing[likes: type].contains(publication.id)
        let count = publication.likeCount(liked: selected)
        Button {
            if selected { sharing[likes: type].remove(publication.id) }
            else { sharing[likes: type].insert(publication.id) }
        } label: {
            LikeCount(count: count, selected: selected)
                .foregroundStyle(selected ? Color(red: 0.83, green: 0.35, blue: 0.45) : Ink.primary)
                .padding(.horizontal, 8)
        }
        .accessibilityLabel("この\(type.rawValue)にいいね")
        .accessibilityValue("\(selected ? "いいね済み" : "未選択")、\(count)件")
        .buttonStyle(ActionStyle())
    }
}

struct SharedDetail<Content: View>: View {
    let type: WorkType
    let publication: Publication
    let showsAuthor: Bool
    var contents: (() -> Void)?
    @ViewBuilder let paper: (@escaping (Bool) -> Void) -> Content
    @Environment(\.dismiss) private var dismiss
    @State private var showingProfile = false
    @State private var minimized = false

    var body: some View {
        ZStack(alignment: .bottom) {
            paper { minimized = $0 }
            CollapsibleBar(compact: $minimized) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                if let contents {
                    Button("目次", action: contents)
                        .buttonStyle(ActionStyle(.secondary))
                }
            } center: {
                if showsAuthor {
                    AuthorButton(author: publication.author) { showingProfile = true }
                } else {
                    BarTitle(title: type.rawValue)
                }
            } trailing: {
                LikeButton(type: type, publication: publication)
            }
        }
        .fullScreenCover(isPresented: $showingProfile) { Profile(user: publication.author) }
        .accessibilityAction(.escape) { dismiss() }
    }
}

private struct AuthorButton: View {
    let author: User
    let open: () -> Void
    @ScaledMetric(relativeTo: .subheadline) private var minimumNameWidth: CGFloat = 48

    var body: some View {
        GeometryReader { bounds in
            Button(action: open) {
                HStack(spacing: 8) {
                    Image(author.avatar)
                        .resizable()
                        .frame(width: 22, height: 22)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                    if bounds.size.width >= 30 + minimumNameWidth {
                        Text(author.name)
                            .lineLimit(1)
                            .secondaryActionLabel()
                    }
                }
            }
            .buttonStyle(ActionStyle())
            .accessibilityLabel("\(author.name)のプロフィール")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct SharedPoemDetail: View {
    let poem: PublishedPoem
    let showsAuthor: Bool

    var body: some View {
        SharedDetail(type: .poem, publication: poem.publication, showsAuthor: showsAuthor) { reading in
            Paper(verses: [Verse(parts: poem.parts)], liked: .constant([]), onReading: reading, single: true)
        }
    }
}

struct SharedSequenceDetail: View {
    let work: PublishedWork<SequenceText>
    let showsAuthor: Bool

    var body: some View {
        SharedDetail(type: .sequence, publication: work.publication, showsAuthor: showsAuthor) { reading in
            Paper(verses: work.content.poems.map { Verse(parts: $0) }, liked: .constant([]),
                  onReading: reading, title: .init(text: work.title, authorName: work.publication.author.name))
        }
    }
}

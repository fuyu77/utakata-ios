import SwiftUI

private struct LikeButton: View {
    let type: WorkType
    let publication: Publication
    @Environment(SharedWorks.self) private var sharedWorks

    var body: some View {
        let state = sharedWorks.likeState(for: publication, in: type)
        Button {
            sharedWorks.toggleLike(publication.id, in: type)
        } label: {
            LikeCount(state: state, showsSelection: true)
                .foregroundStyle(state.isLiked ? Color(red: 0.83, green: 0.35, blue: 0.45) : Ink.primary)
                .padding(.horizontal, 8)
        }
        .accessibilityLabel("この\(type.rawValue)にいいね")
        .accessibilityValue("\(state.isLiked ? "いいね済み" : "未選択")、\(state.count)件")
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

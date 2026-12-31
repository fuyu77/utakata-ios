import SwiftUI

struct LikeCount: View {
    let publication: Publication
    let liked: Bool

    var body: some View {
        let count = publication.likes + (liked ? 1 : 0)
        HStack(spacing: 5) {
            Image(systemName: liked ? "heart.fill" : "heart")
            Text(verbatim: String(count)).monospacedDigit()
        }
        .font(.system(size: 14))
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("いいね")
        .accessibilityValue("\(liked ? "いいね済み" : "未選択")、\(count)件")
    }
}

struct SharedDetail<Content: View>: View {
    let type: WorkType
    let publication: Publication
    @Binding var liked: Set<Int>
    var contents: (() -> Void)?
    @ViewBuilder let paper: (@escaping (Bool) -> Void) -> Content
    @Environment(\.dismiss) private var dismiss
    @State private var minimized = false

    var body: some View {
        let selected = liked.contains(publication.id)
        ZStack(alignment: .bottom) {
            paper { minimized = $0 }
            CollapsibleBar(compact: $minimized) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
            } center: {
                if let contents {
                    Button("目次", action: contents).buttonStyle(ActionStyle(.secondary))
                } else {
                    BarTitle(title: type.rawValue)
                }
            } trailing: {
                Button {
                    if selected { liked.remove(publication.id) }
                    else { liked.insert(publication.id) }
                } label: {
                    LikeCount(publication: publication, liked: selected)
                        .foregroundStyle(selected ? Color(red: 0.83, green: 0.35, blue: 0.45) : Ink.primary)
                        .padding(.horizontal, 8)
                }
                .accessibilityLabel("この\(type.rawValue)にいいね")
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

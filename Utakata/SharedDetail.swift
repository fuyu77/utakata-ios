import SwiftUI

extension Publication {
    func likeCount(liked: Bool) -> Int { likes + (liked ? 1 : 0) }
}

struct LikeCount: View {
    let count: Int
    var selected: Bool?

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: selected == false ? "heart" : "heart.fill")
                .opacity(selected == nil ? 0.72 : 1)
            Text(verbatim: String(count)).monospacedDigit()
        }
        .font(.system(size: 14))
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("いいね")
        .accessibilityValue("\(count)件")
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
        let count = publication.likeCount(liked: selected)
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
                    LikeCount(count: count, selected: selected)
                        .foregroundStyle(selected ? Color(red: 0.83, green: 0.35, blue: 0.45) : Ink.primary)
                        .padding(.horizontal, 8)
                }
                .accessibilityLabel("この\(type.rawValue)にいいね")
                .accessibilityValue("\(selected ? "いいね済み" : "未選択")、\(count)件")
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

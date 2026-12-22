import SwiftUI

enum LibraryTab: String, Hashable {
    case featured = "おすすめ", recent = "新着", following = "フォロー中"
    case poem = "短歌", sequence = "連作", collection = "歌集", poet = "歌人"

    static let feeds: [Self] = [.featured, .recent, .following]
    static let forms: [Self] = [.poem, .sequence, .collection]
}

enum Page: Hashable {
    case poems, sequences, collections, drafts, sequence, collection
    case likes, search, notifications, profile, settings

    static let reading: [Self] = [.poems, .sequences, .collections]
    static let writing: [Self] = [.drafts, .sequence, .collection]
    static let others: [Self] = [.likes, .search, .notifications, .profile, .settings]

    var tabs: [LibraryTab] {
        switch self {
        case .poems, .sequences, .collections: LibraryTab.feeds
        case .likes, .profile: LibraryTab.forms
        case .search: LibraryTab.forms + [.poet]
        default: []
        }
    }

    var label: String {
        switch self {
        case .poems, .drafts: "短歌"
        case .sequences, .sequence: "連作"
        case .collections, .collection: "歌集"
        case .likes: "いいね"
        case .search: "検索"
        case .notifications: "通知"
        case .profile: "マイページ"
        case .settings: "設定"
        }
    }

    var context: String {
        if Self.reading.contains(self) { return "鑑賞　" + label }
        if Self.writing.contains(self) { return "創作　" + label }
        return label
    }
}

struct LibraryMenu: View {
    @Binding var page: Page
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric private var headingSize: CGFloat = 12
    @ScaledMetric private var itemSize: CGFloat = 20

    private var headingWidth: CGFloat { headingSize * 2.4 }
    private let gutter: CGFloat = 32

    var body: some View {
        GeometryReader { bounds in
            // 項目の左端を幅の約36%に置き、見出しはその左に出す。
            let inset = max(16, bounds.size.width * 0.36 - headingWidth - gutter)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    entries(Page.reading, heading: "鑑賞")
                    entries(Page.writing, heading: "創作")
                        .padding(.top, 32)
                    entries(Page.others)
                        .padding(.top, 48)
                }
                .padding(.leading, inset)
                .padding(.trailing, 16)
                .padding(.vertical, 24)
                .frame(minHeight: bounds.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, alignment: .leading, spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
                .padding(.leading, 14)
                .frame(maxWidth: .infinity, minHeight: Paper.barHeight, alignment: .leading)
                .background(.white)
        }
        .foregroundStyle(Color(white: 0.10))
        .buttonStyle(.plain)
        .preferredColorScheme(.light)
        .accessibilityAction(.escape) { dismiss() }
    }

    private func entries(_ items: [Page], heading: String? = nil) -> some View {
        VStack(spacing: 0) {
            ForEach(items, id: \.self) { item in
                let selected = item == page
                HStack(spacing: 0) {
                    Group {
                        if let heading, item == items.first {
                            Text(heading)
                                .font(.custom("HiraMinProN-W3", fixedSize: headingSize))
                                .tracking(headingSize * 0.2)
                                .foregroundStyle(Color(white: 0.45))
                                .accessibilityAddTraits(.isHeader)
                        } else {
                            Color.clear.frame(height: 1)
                        }
                    }
                    .frame(width: headingWidth, alignment: .trailing)

                    Button {
                        page = item
                        dismiss()
                    } label: {
                        HStack(spacing: 0) {
                            Color.clear.frame(width: gutter, height: 8)
                                .overlay { if selected { GlassMark() } }
                            Text(item.label)
                                .font(.custom("HiraMinProN-W3", fixedSize: itemSize))
                                .tracking(itemSize * 0.12)
                        }
                        .frame(maxWidth: .infinity, minHeight: max(48, itemSize * 2.5), alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .accessibilityLabel(item.context)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
        }
    }
}

// 外周の反射と内側の屈折で明暗の向きを反転させる。
private struct GlassMark: View {
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let edge = Color.black.opacity(contrast == .increased ? 0.85 : 0.52)
        Circle()
            .fill(.linearGradient(colors: [.black.opacity(0.16), .white, .white],
                                  startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                Circle().strokeBorder(
                    .linearGradient(colors: [.white, edge, .black.opacity(0.12), edge],
                                    startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.7
                )
                Circle().inset(by: 0.75).strokeBorder(
                    .linearGradient(colors: [.black.opacity(0.28), .clear, .white],
                                    startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.8
                )
            }
            .frame(width: 8, height: 8)
            .shadow(color: .black.opacity(0.14), radius: 0.7, x: 0.4, y: 0.8)
    }
}

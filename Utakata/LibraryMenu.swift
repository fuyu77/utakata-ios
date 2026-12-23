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
    @State private var pendingPage: Page?
    @State private var fading = false
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric private var headingSize: CGFloat = 14
    @ScaledMetric private var itemSize: CGFloat = 20

    private var headingWidth: CGFloat { headingSize * 2.4 }
    private let gutter: CGFloat = 24
    private var tracking: CGFloat { itemSize * 0.12 }

    var body: some View {
        GeometryReader { bounds in
            // 二字の項目を中央に揃え、長い項目の右への張り出しを字間二つ分だけ補う。
            let itemLeading = bounds.size.width / 2 - (itemSize + tracking) - 2 * tracking
            let inset = max(16, itemLeading - headingWidth - gutter)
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
        .task(id: pendingPage) {
            guard let pendingPage else { return }
            // 短いタップでも影を見せ、閉じ始める少し前から消していく。
            do {
                try await Task.sleep(for: .milliseconds(100))
                fading = true
                try await Task.sleep(for: .milliseconds(60))
            } catch {
                return
            }
            page = pendingPage
            dismiss()
        }
        .safeAreaInset(edge: .bottom, alignment: .leading, spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: Paper.barHeight, alignment: .leading)
                .background(.white)
        }
        .allowsHitTesting(pendingPage == nil)
        .foregroundStyle(Color(white: 0.10))
        .buttonStyle(.plain)
        .preferredColorScheme(.light)
        .accessibilityAction(.escape) { dismiss() }
    }

    private func entries(_ items: [Page], heading: String? = nil) -> some View {
        VStack(spacing: 0) {
            ForEach(items, id: \.self) { item in
                HStack(spacing: 0) {
                    Group {
                        if let heading, item == items.first {
                            Text(heading)
                                .font(.custom("HiraMinProN-W3", fixedSize: headingSize))
                                .tracking(headingSize * 0.2)
                                .foregroundStyle(Color(white: 0.32))
                                .accessibilityAddTraits(.isHeader)
                        } else {
                            Color.clear.frame(height: 1)
                        }
                    }
                    .frame(width: headingWidth, alignment: .trailing)

                    Button {
                        guard pendingPage == nil else { return }
                        pendingPage = item
                    } label: {
                        Text(item.label)
                            .font(.custom("HiraMinProN-W3", fixedSize: itemSize))
                            .tracking(item.label.count == 2 ? tracking : tracking / 2)
                    }
                    .buttonStyle(MenuPressStyle(
                        confirmed: pendingPage == item && !fading,
                        inset: gutter, rowHeight: max(48, itemSize * 2.5)
                    ))
                    .accessibilityLabel(item.context)
                    .accessibilityAddTraits(item == page ? .isSelected : [])
                }
            }
        }
    }
}

private struct MenuPressStyle: ButtonStyle {
    let confirmed: Bool
    let inset: CGFloat
    let rowHeight: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let highlighted = configuration.isPressed || confirmed
        return configuration.label
            .background {
                Capsule()
                    .fill(.black.opacity(0.12))
                    .padding(.horizontal, -11)
                    .padding(.vertical, -3)
                    .blur(radius: 5)
                    .opacity(highlighted ? 1 : 0)
                    .animation(.easeOut(duration: highlighted ? 0.08 : 0.16), value: highlighted)
            }
            .padding(.leading, inset)
            .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
            .contentShape(Rectangle())
    }
}

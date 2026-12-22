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

enum CrystalStyle: String, CaseIterable {
    case block = "封入", plate = "薄板"

    func image(for label: String) -> Image {
        // 面取りを横に引き伸ばさないよう、標準の文字幅に合わせた素材を選ぶ。
        let width = switch label.count {
        case 2: 72
        case 3: 92
        default: 134
        }
        return Image(decorative: (self == .block ? "Block" : "Plate") + String(width))
    }
}

struct LibraryMenu: View {
    @Binding var page: Page
    @Binding var crystal: CrystalStyle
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
        .safeAreaInset(edge: .bottom, alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel(page.context + "に戻る")
                Spacer()
                ForEach(CrystalStyle.allCases, id: \.self) { style in
                    Button {
                        crystal = style
                    } label: {
                        Text(style.rawValue)
                            .font(.custom("HiraMinProN-W3", size: 14))
                            .tracking(1.5)
                            .foregroundStyle(Color(white: style == crystal ? 0.1 : 0.45))
                            .frame(minWidth: 58, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityAddTraits(crystal == style ? .isSelected : [])
                }
            }
            .padding(.horizontal, 14)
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
                let embedded = selected && crystal == .block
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
                        page = item
                        dismiss()
                    } label: {
                        Text(item.label)
                            .font(.custom("HiraMinProN-W3", fixedSize: itemSize))
                            .tracking(item.label.count == 2 ? tracking : tracking / 2)
                            // 封入では前面の反射による墨の弱まりと、奥の面に落ちる薄い影を表す。
                            .opacity(embedded ? 0.95 : 1)
                            .shadow(color: .black.opacity(embedded ? 0.13 : 0), radius: 0.7, x: 0.4, y: 1.5)
                            .background {
                                if selected {
                                    // 画像の周囲8ptは投影用。文字組みとタップ領域は変えない。
                                    crystal.image(for: item.label)
                                        .resizable()
                                        .padding(.horizontal, -22)
                                        .padding(.vertical, -13)
                                        .allowsHitTesting(false)
                                }
                            }
                            .padding(.leading, gutter)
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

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

enum MenuLayout: String, CaseIterable {
    case rows = "A", columns = "B", index = "C"
}

struct LibraryMenu: View {
    @Binding var layout: MenuLayout
    @Binding var page: Page
    @Environment(\.dismiss) private var dismiss
    private let ink = Color(red: 0.12, green: 0.36, blue: 0.40)

    var body: some View {
        GeometryReader { bounds in
            ScrollView {
                VStack(spacing: layout == .index ? 28 : 44) {
                    switch layout {
                    case .rows:
                        row("鑑賞", Page.reading)
                        row("創作", Page.writing)
                    case .columns:
                        HStack(alignment: .top, spacing: 36) {
                            column("鑑賞", Page.reading)
                            column("創作", Page.writing)
                        }
                    case .index:
                        entry("鑑賞", Page.reading)
                        entry("創作", Page.writing)
                    }
                    links(Page.others)
                        .padding(.leading, layout == .index ? 96 : 0)
                }
                .frame(maxWidth: layout == .index ? 232 : 288)
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
                .frame(minHeight: bounds.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { controls }
        .buttonStyle(.plain)
        .preferredColorScheme(.light)
        .accessibilityAction(.escape) { dismiss() }
    }

    private func heading(_ name: String) -> some View {
        Text(name)
            .font(.custom("HiraMinProN-W3", size: 14))
            .tracking(3)
            .foregroundStyle(ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var rule: some View {
        Rectangle().fill(ink.opacity(0.32)).frame(height: 0.5)
    }

    private func row(_ name: String, _ items: [Page]) -> some View {
        VStack(spacing: 9) {
            HStack(spacing: 18) {
                rule
                heading(name)
                rule
            }
            .padding(.horizontal, 22)
            HStack(spacing: 0) { buttons(items) }
        }
    }

    private func column(_ name: String, _ items: [Page]) -> some View {
        VStack(spacing: 0) {
            heading(name)
            rule.padding(.vertical, 14).padding(.horizontal, 18)
            links(items)
        }
    }

    private func entry(_ name: String, _ items: [Page]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            heading(name).frame(width: 96, height: 48, alignment: .leading)
            links(items)
        }
    }

    private func links(_ items: [Page]) -> some View {
        VStack(spacing: 0) { buttons(items) }
    }

    private func buttons(_ items: [Page]) -> some View {
        ForEach(items, id: \.self) { item in
            let selected = item == page
            Button {
                page = item
                dismiss()
            } label: {
                Text(item.label)
                    .font(.custom("HiraMinProN-W3", size: items == Page.others && layout != .index ? 17 : 19))
                    .tracking(2)
                    .foregroundStyle(selected ? ink : Color(white: 0.10))
                    .overlay(alignment: .leading) {
                        if selected {
                            Circle().fill(ink).frame(width: 5, height: 5).offset(x: -16)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: layout == .index ? 48 : 50,
                           alignment: layout == .index ? .leading : .center)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(item.context)
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    private var controls: some View {
        HStack(spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer()
            ForEach(MenuLayout.allCases, id: \.self) { option in
                Button {
                    layout = option
                } label: {
                    Text(option.rawValue)
                        .font(.system(size: 15, design: .serif))
                        .foregroundStyle(option == layout ? ink : Color.secondary)
                        .background {
                            if layout == option {
                                Circle().stroke(ink.opacity(0.55), lineWidth: 0.7).frame(width: 29, height: 29)
                            }
                        }
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("配置" + option.rawValue)
                .accessibilityAddTraits(option == layout ? .isSelected : [])
            }
        }
        .padding(.horizontal, 14)
        .frame(height: Paper.barHeight)
        .background(.white)
    }
}

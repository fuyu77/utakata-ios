import SwiftUI

@main
struct UtakataApp: App {
    var body: some Scene {
        WindowGroup { Library() }
    }
}

private struct Screen: Hashable {
    let page: Page
    let tab: LibraryTab?
}

struct Library: View {
    @State private var page = Page.poems
    @State private var selections: [Page: LibraryTab] = [:]
    @State private var minimized = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    @State private var showingMenu = false
    @State private var visited: [Screen] = [Screen(page: .poems, tab: .featured)]

    private var screen: Screen {
        Screen(page: page, tab: selections[page] ?? page.tabs.first)
    }

    @State private var liked = Set<Int>()
    @State private var editing = false
    @State private var arranging = false
    @State private var text = ""
    @State private var title = "潮の町"
    @State private var drafts = [
        "洗ひたるコップの底に海のある朝をふたりで遅れて起きる",
        "洗ひたるグラスの底にまだ海があるから水をそそがずにゐる"
    ]
    @State private var order = [6, 7, 8, 9, 10, 11]

    @State private var destination: ReadingDestination?
    private let poems = Catalog.poems
    private let poets = Catalog.poets

    private func verses(for item: Screen) -> [Verse] {
        switch item.page {
        case .drafts:
            return drafts.indices.reversed().map { Verse(text: drafts[$0], caption: "第\($0 + 1)稿") }
        case .sequence:
            return order.enumerated().map { Verse(parts: poems[$0.element].parts, caption: String($0.offset + 1)) }
        case .collection:
            // 歌集の入口を試すための一章だけの見本。
            return [Verse(text: title, caption: "第一章")] + verses(for: Screen(page: .sequence, tab: nil))
        case .poems:
            // プロトでは水原澪・日野凪・冬野律をフォロー中とする。
            let ids = item.tab == .featured ? Array(poems.indices) : Array(poems.indices.reversed())
            return ids.compactMap { id in
                let poem = poems[id]
                if item.tab == .following && !Catalog.followed.contains(poem.poetIndex) { return nil }
                let poet = poets[poem.poetIndex]
                return Verse(parts: poem.parts, publication: .init(id: id, poet: poet, likes: poem.likes))
            }
        default: return []
        }
    }

    // 後続の画面は、行き先とタブを識別するための見本。
    private func sample(_ item: Screen) -> some View {
        let entries: [String] = switch item.page {
        case .notifications: ["日野 凪さんが「潮の町」にいいねしました", "冬野 律さんにフォローされました"]
        case .settings: ["アカウント", "ブロック管理", "バックアップと復元", "購入", "ご案内・規約"]
        default:
            switch item.tab {
            case .poet: poets.map(\.name)
            case .collection: [Catalog.books[0]]
            case .sequence: [Catalog.titles[0]]
            default:
                poems.indices.filter { id in
                    switch item.page {
                    case .likes: liked.contains(id)
                    case .profile: poems[id].poetIndex == 0
                    default: true
                    }
                }.map { poems[$0].parts.map(\.text).joined() }
            }
        }
        return ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text(item.page.context + "　／　見本").foregroundStyle(.secondary)
                if entries.isEmpty { Text("いいねした短歌はありません") }
                ForEach(item.tab == .recent ? Array(entries.reversed()) : entries, id: \.self) { entry in
                    Text(entry)
                }
            }
            .font(.custom("HiraMinProN-W3", size: 17))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(32)
            .padding(.bottom, Paper.barHeight)
        }
    }

    private var canMinimize: Bool {
        page == .poems && !voiceOver
    }

    private var barAnimation: Animation? {
        reduceMotion ? nil : .timingCurve(0.35, 0, 0.28, 1, duration: 0.30)
    }

    private func barContent(compact: Bool) -> some View {
        HStack {
            Button {
                minimized = false
                showingMenu = true
            } label: { BarIcon.menu }
                .accessibilityLabel("メニュー")
            Spacer()
            Group {
                switch page {
                case .drafts:
                    Button("別案") { edit(drafts.last ?? "") }
                case .sequence:
                    Button("構成") { arranging = true }
                case .collection:
                    Button("連作") { page = .sequence }
                case .poems, .sequences, .collections:
                    Button { page = .drafts } label: { BarIcon.pencil }
                        .accessibilityLabel("創作　短歌")
                default: EmptyView()
                }
            }
            .opacity(compact ? 0 : 1)
            .allowsHitTesting(!compact)
            .accessibilityHidden(compact)
        }
        .padding(.horizontal, 2)
        .frame(height: Paper.barHeight)
        .overlay {
            if let tab = screen.tab {
                LibraryTabs(tabs: page.tabs, selection: Binding(
                    get: { tab },
                    set: { selections[page] = $0 }
                ))
                    .padding(.horizontal, 48)
                    .opacity(compact ? 0 : 1)
                    .allowsHitTesting(!compact)
                    .accessibilityHidden(compact)
            } else {
                Text(page == .sequence ? title : page == .collection ? "歌集（見本）" : page.context)
                    .font(.custom("HiraMinProN-W3", size: 16))
                    .tracking(2).lineLimit(1).padding(.horizontal, 60)
            }
        }
    }

    private var bottomBar: some View {
        let compact = canMinimize && minimized
        return GeometryReader { bounds in
            // 中身の配置を固定し、ガラスと同じ輪郭で左のメニューまで閉じる。
            barContent(compact: compact)
                .frame(width: bounds.size.width)
                .background(.white.opacity(!page.tabs.isEmpty ? 0.7 : 0))
                .frame(width: compact ? Paper.barHeight : bounds.size.width, alignment: .leading)
                .clipShape(Capsule())
                .contentShape(Capsule())
                .glassEffect(.regular, in: Capsule())
                .animation(barAnimation, value: compact)
        }
        .frame(height: Paper.barHeight)
        .padding(.horizontal, 12)
    }

    var body: some View {
        // 一度開いた紙面は残し、横送り・縦スクロール・拡大の位置をそのまま保つ。
        ZStack {
            ForEach(visited, id: \.self) { item in
                Group {
                    switch item.page {
                    case .poems, .drafts, .sequence, .collection:
                        Paper(verses: verses(for: item), liked: $liked, onOpen: { route in
                            if item == screen { destination = route }
                        }) { reading in
                            if item == screen && canMinimize { minimized = reading }
                        }
                    case .sequences, .collections:
                        WorkList(form: item.page == .sequences ? .sequence : .collection,
                                 feed: item.tab) { destination = $0 }
                    default: sample(item)
                    }
                }
                .opacity(item == screen ? 1 : 0)
                .allowsHitTesting(item == screen)
                .accessibilityHidden(item != screen)
            }
        }
        .overlay(alignment: .bottom) { bottomBar }
        .onChange(of: screen) { _, new in
            if !visited.contains(new) { visited.append(new) }
            minimized = false
        }
        .onChange(of: canMinimize) { minimized = false }
        .tint(.primary)
        .preferredColorScheme(Page.writing.contains(page) ? nil : .light)
        .fullScreenCover(item: $destination) { route in
            Reader(root: route, liked: $liked)
        }
        .fullScreenCover(isPresented: $showingMenu) {
            LibraryMenu(page: $page)
        }
        .sheet(isPresented: $editing) {
            NavigationStack {
                TextEditor(text: $text)
                    .font(.custom("HiraMinProN-W3", size: 19))
                    .lineSpacing(10).padding()
                    .navigationTitle("別案（終了時に消去）")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("取消") { editing = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("比較") {
                                drafts.append(text.trimmingCharacters(in: .whitespacesAndNewlines))
                                page = .drafts
                                editing = false
                            }.disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
            }
            .interactiveDismissDisabled()
        }
        .sheet(isPresented: $arranging) {
            NavigationStack {
                List {
                    TextField("連作の題", text: $title)
                    ForEach(order, id: \.self) { id in
                        Text(poems[id].parts.map(\.text).joined()).font(.custom("HiraMinProN-W3", size: 16))
                    }
                    .onMove { order.move(fromOffsets: $0, toOffset: $1) }
                }
                .environment(\.editMode, .constant(.active))
                .navigationTitle("連作の構成")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { Button("通読") { arranging = false } }
            }
        }
    }

    private func edit(_ original: String) {
        text = original
        editing = true
    }
}

private struct SelectedTabBounds: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

private struct TabLens: View {
    var body: some View {
        // 左上からの光を想定し、外周と面取り部分で明暗を反転する。
        let edge = Color(red: 0.09, green: 0.23, blue: 0.25)
        let rim = [0.46, 0.31, 0.21, 0.255, 0.35].map { edge.opacity($0) }
        return ZStack {
            Capsule().strokeBorder(
                .linearGradient(colors: rim, startPoint: .leading, endPoint: .trailing),
                lineWidth: 0.5
            )
            Capsule().inset(by: 0.5).strokeBorder(
                .linearGradient(colors: [.white, .clear, edge.opacity(0.14)],
                                startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 0.8
            )
        }
        .mask {
            LinearGradient(colors: [.black, .black.opacity(0.48), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

enum BarIcon: View {
    case menu, close, pencil

    var body: some View {
        // 24 × 24 の原図を 22pt で表示。線の多い鉛筆は少し細くする。
        Path { path in
            switch self {
            case .menu:
                for y: CGFloat in [8.75, 15.25] {
                    path.move(to: CGPoint(x: 2.5, y: y))
                    path.addLine(to: CGPoint(x: 21.5, y: y))
                }
            case .close:
                path.move(to: CGPoint(x: 5, y: 5))
                path.addLine(to: CGPoint(x: 19, y: 19))
                path.move(to: CGPoint(x: 5, y: 19))
                path.addLine(to: CGPoint(x: 19, y: 5))
            case .pencil:
                let left = CGPoint(x: 5.1, y: 16.1)
                let right = CGPoint(x: 7.9, y: 18.9)
                path.move(to: CGPoint(x: 3.5, y: 20.5))
                path.addLine(to: left)
                path.addLine(to: CGPoint(x: 18.1, y: 3.1))
                path.addLine(to: CGPoint(x: 20.9, y: 5.9))
                path.addLine(to: right)
                path.closeSubpath()
                path.move(to: left)
                path.addLine(to: right)
            }
        }
        .stroke(style: StrokeStyle(lineWidth: self == .menu ? 1.3 : 1.05, lineJoin: .round))
        .frame(width: 24, height: 24)
        .scaleEffect(22.0 / 24)
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
    }
}


struct LibraryTabs: View {
    let tabs: [LibraryTab]
    @Binding var selection: LibraryTab
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var labelWidths: [LibraryTab: CGFloat] = [:]
    @State private var tabWidth: CGFloat = 0
    private func labelOffset(for feed: LibraryTab) -> CGFloat {
        let feeds = tabs
        guard feeds.count == 3, feed != feeds[1],
              let left = labelWidths[feeds[0]], let middle = labelWidths[feeds[1]],
              let right = labelWidths[feeds[2]] else { return 0 }

        // 中央を固定し、両端に半間隔ずつ、文字間に一間隔ずつ配る。
        let leftGap = tabWidth - (left + middle) / 2
        let rightGap = tabWidth - (middle + right) / 2
        let idealGap = tabWidth - (left + middle + right) / 3
        // 左右の文字は内側にだけ動かし、隣のガラスとの間に4pt残す。
        let gap = min(idealGap, leftGap, rightGap)
        let isLeft = feed == feeds.first
        let limit = max(0, (tabWidth - max(isLeft ? left : right, middle)) / 2 - 4)
        let shift = min((isLeft ? leftGap : rightGap) - gap, limit)
        return isLeft ? shift : -shift
    }

    var body: some View {
        let slide = Animation.timingCurve(0.35, 0, 0.28, 1, duration: 0.22)
        return HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { feed in
                let selected = selection == feed
                Button {
                    selection = feed
                } label: {
                    Text(feed.rawValue)
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .tracking(1.2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(selected ? Color.primary : Color(white: 0.37))
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                            labelWidths[feed] = width
                        }
                        .frame(minWidth: 44, minHeight: 44)
                        .anchorPreference(key: SelectedTabBounds.self, value: .bounds) {
                            selected ? $0 : nil
                        }
                        .offset(x: labelOffset(for: feed))
                        .frame(minWidth: 44, maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .frame(maxWidth: 288)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            tabWidth = width / CGFloat(tabs.count)
        }
        .backgroundPreferenceValue(SelectedTabBounds.self) { anchor in
            if let anchor {
                GeometryReader { proxy in
                    let bounds = proxy[anchor]
                    let glassWidth = proxy.size.width / CGFloat(tabs.count)
                    TabLens()
                        .frame(width: glassWidth, height: 31)
                        .position(x: bounds.midX, y: bounds.midY)
                        .animation(reduceMotion ? nil : slide, value: selection)
                }
                .allowsHitTesting(false)
            }
        }
    }
}

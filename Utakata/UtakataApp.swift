import SwiftUI

@main
struct UtakataApp: App {
    var body: some Scene {
        WindowGroup { Library() }
    }
}

enum Page: String, CaseIterable {
    case featured = "おすすめ", recent = "新着", following = "フォロー中"
    case drafts = "下書き", sequence = "連作", collection = "歌集"

    static let feeds: [Page] = [.featured, .recent, .following]
}

struct Library: View {
    @State private var page = Page.featured
    @State private var authorDisplay = AuthorDisplay.image
    @State private var likeDisplay = LikeDisplay.count
    @State private var glassBar = true
    @State private var minimized = false
    @State private var labelWidths: [Page: CGFloat] = [:]
    @State private var tabWidth: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    private enum ContentsStyle: String, Identifiable, CaseIterable {
        case sheet = "シート", fullScreen = "全画面"
        var id: Self { self }
    }

    @State private var contentsStyle = ContentsStyle.sheet
    @State private var contents: ContentsStyle?
    @State private var previousPage: Page?
    @State private var visited: Set<Page> = [.featured]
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

    private let poems: [(parts: [Verse.Part], poetIndex: Int, likes: Int)] = [
        ([.text("冬の"), .ruby("駅", "えき"), .text("ひとりが海のほうを向きやがてみんなが海のほう向く")], 0, 12),
        ([.combined("12"), .text("月のカレンダーだけ残されて海まで見える部屋になりたり")], 1, 0),
        ([.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")], 2, 3),
        ([.text("母の字のままのわたしの名をつけて春のひかりに傘をひらいた")], 3, 108),
        ([.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")], 4, 5),
        ([.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")], 5, 27),
        // 連作「潮の町」
        ([.text("遠ざかる船を見てゐる人たちの背中をひとつづつ過ぎてゆく")], 0, 1),
        ([.text("海沿ひの町に時計を買ひに来て時刻を訊けば波の音する")], 0, 8),
        ([.text("きみのゐた椅子を窓辺に移し終へ海の広さにすこし驚く")], 0, 26),
        ([.text("バス停の名前にのこる造船所ひとり降りれば風ばかり吹く")], 0, 4),
        ([.text("まつすぐに水を引きたる跡のあり朝の埠頭に犬とわたしと")], 0, 19),
        ([.text("夜の海ひとつの窓を消すやうに遠くの船の灯の消えてゆく")], 0, 2),
        // 新着とフォロー中の先頭が重ならないよう、未フォローの歌人の新作を並べる。
        ([.text("夕立のあとの舗道をゆく人の傘の先からこぼれゆく空")], 1, 7),
        ([.text("図書館の窓に映ったわたしにも栞をはさむところが見える")], 3, 3),
        ([.text("踏切をわたるあひだに鳴りやみて秋の虫らの声にもどりぬ")], 5, 12),
        ([.text("マフラーをほどけば髪に残りたる冬の電車のにほひがしたり")], 1, 0),
        ([.text("たんぽぽの綿毛を吹いたその口でまだ言はないでほしいさよなら")], 3, 5),
        ([.text("かたはうの手袋だけが塀の上ひらいたままで朝を迎へる")], 5, 2),
        ([.text("金木犀どこに咲くのかわからぬまま君と歩幅のそろふ坂道")], 1, 1),
    ]
    private let poets = [
        Poet(name: "水原 澪", avatar: .sea),
        Poet(name: "小野 梢", avatar: .hills),
        Poet(name: "日野 凪", avatar: .sunset),
        Poet(name: "佐野 文", avatar: .flower),
        Poet(name: "冬野 律", avatar: .moon),
        Poet(name: "木下 環", avatar: .leaf)
    ]

    private func verses(for page: Page) -> [Verse] {
        switch page {
        case .drafts:
            return drafts.indices.reversed().map { Verse(text: drafts[$0], caption: "第\($0 + 1)稿") }
        case .sequence:
            return order.enumerated().map { Verse(parts: poems[$0.element].parts, caption: String($0.offset + 1)) }
        case .collection:
            // 歌集の入口を試すための一章だけの見本。
            return [Verse(text: title, caption: "第一章")] + verses(for: .sequence)
        case .featured, .recent, .following:
            // プロトでは水原澪・日野凪・冬野律をフォロー中とする。
            let ids = page == .featured ? Array(poems.indices) : Array(poems.indices.reversed())
            let followedPoets = [0, 2, 4]
            return ids.compactMap { id in
                let poem = poems[id]
                if page == .following && !followedPoets.contains(poem.poetIndex) { return nil }
                let poet = poets[poem.poetIndex]
                return Verse(parts: poem.parts, publication: .init(id: id, poet: poet, likes: poem.likes))
            }
        }
    }

    private var usesGlass: Bool {
        if #available(iOS 26, *) { return glassBar }
        return false
    }

    private var canMinimize: Bool {
        usesGlass && Page.feeds.contains(page) && !voiceOver
    }

    private var barAnimation: Animation? {
        reduceMotion ? nil : .timingCurve(0.35, 0, 0.28, 1, duration: 0.30)
    }

    private func labelOffset(for feed: Page) -> CGFloat {
        let feeds = Page.feeds
        guard usesGlass, feeds.count == 3, feed != feeds[1],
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

    private var feedTabs: some View {
        let slide = Animation.timingCurve(0.35, 0, 0.28, 1, duration: 0.22)
        return HStack(spacing: usesGlass ? 0 : 18) {
            ForEach(Page.feeds, id: \.self) { feed in
                let selected = page == feed
                Button {
                    page = feed
                } label: {
                    Text(feed.rawValue)
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .tracking(1.2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(selected ? Color.primary : Color(white: 0.37))
                        .overlay(alignment: .bottom) {
                            if selected && !usesGlass {
                                Rectangle().frame(width: 18, height: 0.75).offset(y: 7)
                            }
                        }
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                            labelWidths[feed] = width
                        }
                        .frame(minWidth: 44, minHeight: 44)
                        .anchorPreference(key: SelectedTabBounds.self, value: .bounds) {
                            selected ? $0 : nil
                        }
                        .offset(x: labelOffset(for: feed))
                        .frame(minWidth: 44, maxWidth: usesGlass ? .infinity : nil)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .frame(maxWidth: usesGlass ? 288 : nil)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            tabWidth = width / CGFloat(Page.feeds.count)
        }
        .backgroundPreferenceValue(SelectedTabBounds.self) { anchor in
            if usesGlass, let anchor {
                GeometryReader { proxy in
                    let bounds = proxy[anchor]
                    let glassWidth = proxy.size.width / CGFloat(Page.feeds.count)
                    TabLens()
                        .frame(width: glassWidth, height: 31)
                        .position(x: bounds.midX, y: bounds.midY)
                        .animation(reduceMotion ? nil : slide, value: page)
                }
                .allowsHitTesting(false)
            }
        }
    }

    private func barContent(compact: Bool) -> some View {
        HStack {
            Button {
                minimized = false
                contents = contentsStyle
            } label: { BarIcon.menu }
                .accessibilityLabel("目次")
            Spacer()
            Group {
                switch page {
                case .drafts:
                    Button("別案") { edit(drafts.last ?? "") }
                case .sequence:
                    Button("構成") { arranging = true }
                case .collection:
                    Button("連作") { page = .sequence }
                default:
                    Button { page = .drafts } label: { BarIcon.pencil }
                        .accessibilityLabel("下書き")
                }
            }
            .opacity(compact ? 0 : 1)
            .allowsHitTesting(!compact)
            .accessibilityHidden(compact)
        }
        .padding(.horizontal, 2)
        .frame(height: Paper.barHeight)
        .overlay {
            if Page.feeds.contains(page) {
                feedTabs
                    .padding(.horizontal, 48)
                    .opacity(compact ? 0 : 1)
                    .allowsHitTesting(!compact)
                    .accessibilityHidden(compact)
            } else {
                Text(page == .sequence ? title : page == .collection ? "歌集（見本）" : page.rawValue)
                    .font(.custom("HiraMinProN-W3", size: 16))
                    .tracking(2).lineLimit(1).padding(.horizontal, 60)
            }
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        if #available(iOS 26, *), usesGlass {
            let compact = canMinimize && minimized
            GeometryReader { bounds in
                // 中身の配置を固定し、ガラスと同じ輪郭で左の目次まで閉じる。
                barContent(compact: compact)
                    .frame(width: bounds.size.width)
                    .background(.white.opacity(Page.feeds.contains(page) ? 0.7 : 0))
                    .frame(width: compact ? Paper.barHeight : bounds.size.width, alignment: .leading)
                    .clipShape(Capsule())
                    .contentShape(Capsule())
                    .glassEffect(.regular, in: Capsule())
                    .animation(barAnimation, value: compact)
            }
            .frame(height: Paper.barHeight)
            .padding(.horizontal, 12)
        } else {
            barContent(compact: false)
                .padding(.horizontal, 12)
                .background(Color(uiColor: .systemBackground))
        }
    }

    var body: some View {
        // 一度開いた紙面は残し、横送り・縦スクロール・拡大の位置をそのまま保つ。
        ZStack {
            ForEach(Page.allCases, id: \.self) { item in
                if visited.contains(item) || item == page {
                    Paper(verses: verses(for: item), authorDisplay: authorDisplay,
                          likeDisplay: likeDisplay, liked: $liked) { reading in
                        if item == page && canMinimize { minimized = reading }
                    }
                    .opacity(item == page ? 1 : 0)
                    .allowsHitTesting(item == page)
                    .accessibilityHidden(item != page)
                }
            }
        }
        .overlay(alignment: .bottom) { bottomBar }
        .onChange(of: page) { old, new in
            visited.insert(new)
            previousPage = old
            minimized = false
        }
        .onChange(of: canMinimize) { minimized = false }
        .tint(.primary)
        .preferredColorScheme(Page.feeds.contains(page) ? .light : nil)
        .sheet(isPresented: presenting(.sheet)) {
            contentsView.presentationDetents([.fraction(0.8), .large])
        }
        .fullScreenCover(isPresented: presenting(.fullScreen)) { contentsView }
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

    private func presenting(_ style: ContentsStyle) -> Binding<Bool> {
        Binding(get: { contents == style }, set: { if !$0 { contents = nil } })
    }

    private var contentsView: some View {
        NavigationStack {
            List {
                Section("読む") { links(Page.feeds) }
                Section("詠む") { links([.drafts, .sequence, .collection]) }
                Section("表示設定") {
                    Picker("次に開く目次", selection: $contentsStyle) {
                        ForEach(ContentsStyle.allCases) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }
                    if #available(iOS 26.0, *) {
                        Toggle("下部バーにLiquid Glassを使う", isOn: $glassBar)
                    }
                    Picker("作者表示", selection: $authorDisplay) {
                        ForEach(AuthorDisplay.allCases, id: \.self) { option in
                            Text(option.rawValue)
                        }
                    }
                    Picker("いいね表示", selection: $likeDisplay) {
                        ForEach(LikeDisplay.allCases, id: \.self) { option in
                            Text(option.rawValue)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("目次")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { contents = nil }
                }
                if let previousPage {
                    ToolbarItem(placement: .primaryAction) {
                        Button("\(previousPage.rawValue)に戻る") {
                            page = previousPage
                            contents = nil
                        }
                    }
                }
            }
        }
    }

    private func links(_ pages: [Page]) -> some View {
        ForEach(pages, id: \.self) { item in
            Button {
                page = item
                contents = nil
            } label: {
                HStack {
                    Text(item.rawValue).font(.custom("HiraMinProN-W3", size: 18))
                    Spacer()
                    if page == item { Image(systemName: "checkmark").accessibilityLabel("現在地") }
                }.frame(minHeight: 40)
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

private enum BarIcon: View {
    case menu, pencil

    var body: some View {
        // 24 × 24 の原図を 22pt で表示。線の多い鉛筆は少し細くする。
        Path { path in
            switch self {
            case .menu:
                for y: CGFloat in [8.75, 15.25] {
                    path.move(to: CGPoint(x: 2.5, y: y))
                    path.addLine(to: CGPoint(x: 21.5, y: y))
                }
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

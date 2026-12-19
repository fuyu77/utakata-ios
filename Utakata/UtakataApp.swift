import SwiftUI

@main
struct UtakataApp: App {
    var body: some Scene {
        WindowGroup { Library() }
    }
}

enum Page: String, CaseIterable {
    case featured = "おすすめ", recent = "新着", following = "フォロー中"
    case drafts = "下書き", sequence = "連作"

    static let feeds: [Page] = [.featured, .recent, .following]
}

struct Library: View {
    @State private var page = Page.featured
    @State private var authorDisplay = AuthorDisplay.image
    @State private var likeDisplay = LikeDisplay.count
    @State private var glassBar = true
    @State private var standardTabs = false
    @State private var minimized = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    @State private var contents = false
    @State private var editing = false
    @State private var arranging = false
    @State private var text = ""
    @State private var title = "潮の町"
    @State private var drafts = [
        "洗ひたるコップの底に海のある朝をふたりで遅れて起きる",
        "洗ひたるグラスの底にまだ海があるから水をそそがずにゐる"
    ]
    @State private var order = [6, 7, 8, 9, 10, 11]

    private let poems: [[Verse.Part]] = [
        [.text("冬の"), .ruby("駅", "えき"), .text("ひとりが海のほうを向きやがてみんなが海のほう向く")],
        [.combined("12"), .text("月のカレンダーだけ残されて海まで見える部屋になりたり")],
        [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
        [.text("母の字のままのわたしの名をつけて春のひかりに傘をひらいた")],
        [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
        [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
        [.text("遠ざかる船を見てゐる人たちの背中をひとつづつ過ぎてゆく")],
        [.text("海沿ひの町に時計を買ひに来て時刻を訊けば波の音する")],
        [.text("きみのゐた椅子を窓辺に移し終へ海の広さにすこし驚く")],
        [.text("バス停の名前にのこる造船所ひとり降りれば風ばかり吹く")],
        [.text("まつすぐに水を引きたる跡のあり朝の埠頭に犬とわたしと")],
        [.text("夜の海ひとつの窓を消すやうに遠くの船の灯の消えてゆく")],
    ]
    private let likeCounts = [12, 0, 3, 108, 5, 27, 1, 8, 26, 4, 19, 2]
    private let poets = [
        Poet(name: "水原 澪", avatar: .sea),
        Poet(name: "小野 梢", avatar: .hills),
        Poet(name: "日野 凪", avatar: .sunset),
        Poet(name: "佐野 文", avatar: .flower),
        Poet(name: "冬野 律", avatar: .moon),
        Poet(name: "木下 環", avatar: .leaf)
    ]

    private func poetIndex(for id: Int) -> Int {
        id < poets.count ? id : 0
    }

    private var verses: [Verse] {
        switch page {
        case .drafts:
            return drafts.indices.reversed().map { Verse(text: drafts[$0], caption: "第\($0 + 1)稿") }
        case .sequence:
            return order.enumerated().map { Verse(parts: poems[$0.element], caption: String($0.offset + 1)) }
        case .featured, .recent, .following:
            // プロトでは水原澪・日野凪・冬野律をフォロー中とする。
            let ids = page == .featured ? Array(poems.indices) : Array(poems.indices.reversed())
            let followedPoets = [0, 2, 4]
            return ids.compactMap { id in
                let index = poetIndex(for: id)
                if page == .following && !followedPoets.contains(index) { return nil }
                let poet = poets[index]
                return Verse(parts: poems[id], publication: .init(id: id, poet: poet, likes: likeCounts[id]))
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
        reduceMotion ? nil : .spring(duration: 0.46, bounce: 0.22)
    }

    private var feedTabs: some View {
        HStack(spacing: 18) {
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
                        .frame(minWidth: 44, minHeight: 44)
                        .anchorPreference(key: SelectedTabBounds.self, value: .bounds) {
                            selected ? $0 : nil
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .backgroundPreferenceValue(SelectedTabBounds.self) { anchor in
            if usesGlass, let anchor {
                GeometryReader { proxy in
                    let bounds = proxy[anchor]
                    TabLens()
                        .frame(width: bounds.width + 16, height: 36)
                        .keyframeAnimator(initialValue: CGFloat(1), trigger: reduceMotion ? nil : page) { lens, stretch in
                            lens.scaleEffect(x: stretch, y: 1 / sqrt(stretch))
                        } keyframes: { _ in
                            // 移動中だけ伸ばし、着地までに元の幅へ戻す。
                            CubicKeyframe(1.17, duration: 0.10, endVelocity: 0)
                            CubicKeyframe(1, duration: 0.22, startVelocity: 0, endVelocity: 0)
                        }
                        .position(x: bounds.midX, y: bounds.midY)
                        .animation(reduceMotion ? nil : .timingCurve(0.22, 0.8, 0.28, 1, duration: 0.32), value: bounds)
                }
                .allowsHitTesting(false)
            }
        }
    }

    private func barContent(compact: Bool) -> some View {
        HStack {
            Button {
                minimized = false
                contents = true
            } label: { BarIcon.menu }
                .accessibilityLabel("目次")
            Spacer()
            Group {
                switch page {
                case .drafts:
                    Button("別案") { edit(drafts.last ?? "") }
                case .sequence:
                    Button("構成") { arranging = true }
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
                Group {
                    if usesGlass && standardTabs {
                        Picker("読む", selection: $page) {
                            ForEach(Page.feeds, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    } else {
                        feedTabs
                    }
                }
                .padding(.horizontal, 48)
                .opacity(compact ? 0 : 1)
                .allowsHitTesting(!compact)
                .accessibilityHidden(compact)
            } else {
                Text(page == .sequence ? title : page.rawValue)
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
                    .modifier(BarGlass(width: bounds.size.width, expansion: compact ? 0 : 1))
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
        Paper(verses: verses, authorDisplay: authorDisplay, likeDisplay: likeDisplay) { reading in
            if canMinimize { minimized = reading }
        }
        .overlay(alignment: .bottom) { bottomBar }
        .onChange(of: page) { minimized = false }
        .onChange(of: canMinimize) { minimized = false }
        .tint(.primary)
        .preferredColorScheme(Page.feeds.contains(page) ? .light : nil)
        .sheet(isPresented: $contents) {
            NavigationStack {
                List {
                    Section("読む") { links(Page.feeds) }
                    if #available(iOS 26.0, *) {
                        Toggle("下部バーにLiquid Glassを使う", isOn: $glassBar)
                        if glassBar {
                            Toggle("標準のセグメントで切り替える", isOn: $standardTabs)
                        }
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
                    Section("詠む") { links([.drafts, .sequence]) }
                }
                .listStyle(.plain)
                .navigationTitle("目次")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { Button("閉じる") { contents = false } }
            }
            .presentationDetents([.medium, .large])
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
                        Text(poems[id].map(\.text).joined()).font(.custom("HiraMinProN-W3", size: 16))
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

    private func links(_ pages: [Page]) -> some View {
        ForEach(pages, id: \.self) { item in
            Button {
                page = item
                contents = false
            } label: {
                HStack {
                    Text(item.rawValue).font(.custom("HiraMinProN-W3", size: 18))
                    Spacer()
                    if page == item { Image(systemName: "checkmark") }
                }.frame(minHeight: 40)
            }
        }
    }

    private func edit(_ original: String) {
        text = original
        editing = true
    }
}

@available(iOS 26, *)
private struct BarGlass: ViewModifier, Animatable {
    let width: CGFloat
    var expansion: CGFloat

    var animatableData: CGFloat {
        get { expansion }
        set { expansion = newValue }
    }

    func body(content: Content) -> some View {
        // ばねが端を越える分だけ抑え、画面幅によらず目次と左右の余白を守る。
        let progress = min(max(expansion, 0), 1)
        let rebound = 8 * tanh((expansion - progress) * 14)
        let length = Paper.barHeight + (width - Paper.barHeight) * progress + rebound
        content
            .frame(width: length, alignment: .leading)
            .clipShape(Capsule())
            .contentShape(Capsule())
            .glassEffect(.regular.interactive(), in: Capsule())
            .scaleEffect(x: 1, y: 1 - rebound / 100)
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
        Capsule()
            .fill(.white.opacity(0.12))
            .overlay {
                // 角度の違う反射を縁だけに重ね、文字の下は明るく保つ。
                Capsule().strokeBorder(
                    .linearGradient(colors: [.black.opacity(0.42), .black.opacity(0.10),
                                             .black.opacity(0.32), .black.opacity(0.12), .black.opacity(0.44)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.67
                )
                .shadow(color: .black.opacity(0.26), radius: 0.55, y: 0.75)
                Capsule().inset(by: 0.67).strokeBorder(
                    .linearGradient(colors: [.white, .black.opacity(0.10), .white],
                                    startPoint: .bottomLeading, endPoint: .topTrailing),
                    lineWidth: 1
                )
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

import SwiftUI

enum Catalog {
    static let poems: [(parts: [Verse.Part], poetIndex: Int, likes: Int)] = [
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
    static let poets = [
        Poet(name: "水原 澪", avatar: .sea),
        Poet(name: "小野 梢", avatar: .hills),
        Poet(name: "日野 凪", avatar: .sunset),
        Poet(name: "佐野 文", avatar: .flower),
        Poet(name: "冬野 律", avatar: .moon),
        Poet(name: "木下 環", avatar: .leaf)
    ]

    static let followed = [0, 2, 4]
    static let titles = ["潮の町", "遠雷", "花のあと", "月の裏側", "硝子の庭", "夕立"]
    static let books = ["海のある朝", "九月の手紙", "ひかりの跡", "窓辺の季節", "冬の駅", "風の向き"]

    struct Chapter {
        let title: String
        let verses: [Verse]

        init(_ title: String, _ parts: [[Verse.Part]]) {
            self.title = title
            verses = parts.enumerated().map { Verse(parts: $0.element, caption: String($0.offset + 1)) }
        }
    }

    // 公開時の配列。創作側で題や順序を変えても紙面には反映しない。
    static let sequences = [
        Chapter(titles[0], (6...11).map { poems[$0].parts }),
        Chapter(titles[1], [poems[12].parts, poems[18].parts]),
        Chapter(titles[2], [poems[2].parts, [.text("花のあと花のかたちの影のこる白いテーブルクロスをたたむ")]]),
        Chapter(titles[3], [poems[13].parts, poems[3].parts]),
        Chapter(titles[4], [poems[4].parts, [.text("指先で窓をぬぐへばその幅にひとすぢ春の庭があらはる")]]),
        Chapter(titles[5], [poems[14].parts, poems[5].parts])
    ]
    static let chapters: [[Chapter]] = [
        [sequences[0], Chapter("始発", [poems[0].parts, [.text("波音をひと駅ぶんのこしては朝の列車が山へと曲がる")]])],
        [sequences[1], Chapter("年の暮れ", [poems[15].parts, poems[1].parts])],
        [sequences[2], Chapter("灯り", [[.text("ひとつづつ灯りはじめる窓の数かぞへるうちに夜になりたり")], [.text("階段の途中で聞いた口笛のつづきを吹いて鍵を取り出す")]])],
        [sequences[3], Chapter("綿毛", [poems[16].parts, [.text("風のゆく先を見てゐる子の髪に遠くの春がひとつとまつた")]])],
        [sequences[4], Chapter("初夏", [[.text("水を打つひとの背中のむかうからひかりは庭を渡りはじめる")], [.text("青い実のひとつを拾ふ手のひらに昨日の雨のつめたさがある")]])],
        [sequences[5], Chapter("帰路", [poems[17].parts, [.text("橋の上まで来て傘をたたむとき雨の匂ひの川を見下ろす")]])]
    ]
}

enum ReadingDestination: Hashable, Identifiable {
    case poem(Int), sequence(Int), book(Int), chapter(Int, Int), poet(Int)

    var id: Self { self }

    var author: Int {
        switch self {
        case .poem(let id): Catalog.poems[id].poetIndex
        case .sequence(let id), .book(let id), .chapter(let id, _), .poet(let id): id
        }
    }

    var title: String {
        switch self {
        case .poem: "短歌"
        case .sequence(let id): Catalog.titles[id]
        case .book(let id), .chapter(let id, _): Catalog.books[id]
        case .poet(let id): Catalog.poets[id].name
        }
    }
}

struct WorkList: View {
    let form: LibraryTab
    var feed: LibraryTab? = nil
    var author: Int? = nil
    let open: (ReadingDestination) -> Void

    private var works: [ReadingDestination] {
        var entries: [ReadingDestination]
        switch form {
        case .poem: entries = Catalog.poems.indices.map(ReadingDestination.poem)
        case .sequence: entries = Catalog.sequences.indices.map(ReadingDestination.sequence)
        case .collection: entries = Catalog.books.indices.map(ReadingDestination.book)
        default: return []
        }
        if feed == .recent { entries.reverse() }
        return entries.filter { work in
            (author == nil || work.author == author) &&
            (feed != .following || Catalog.followed.contains(work.author))
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(works) { work in
                    Button { open(work) } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            if case .poem(let id) = work {
                                Text(Catalog.poems[id].parts.map(\.text).joined()).lineSpacing(6)
                            } else {
                                Text(work.title)
                            }
                            if author == nil {
                                Text(Catalog.poets[work.author].name)
                                    .font(.custom("HiraMinProN-W3", size: 14)).foregroundStyle(.secondary)
                            }
                        }
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 22)
                        .contentShape(Rectangle())
                    }
                    Divider()
                }
            }
            .buttonStyle(.plain)
            .font(.custom("HiraMinProN-W3", size: 18))
            .padding(.horizontal, 32)
            .padding(.bottom, Paper.barHeight + 24)
        }
    }
}

struct Reader: View {
    let root: ReadingDestination
    @Binding var liked: Set<Int>
    @State private var path: [ReadingDestination] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack(path: $path) {
            page(root)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("閉じる", systemImage: "xmark") { dismiss() }
                    }
                }
                .navigationDestination(for: ReadingDestination.self) { page($0) }
        }
        .tint(.primary)
        .preferredColorScheme(.light)
    }

    private func page(_ route: ReadingDestination) -> some View {
        VStack(spacing: 0) {
            if case .poet(let author) = route {
                PoetPage(author: author) { path.append($0) }
            } else {
                Button(Catalog.poets[route.author].name) {
                    if path.last != nil && (path.dropLast().last ?? root) == .poet(route.author) {
                        path.removeLast()
                    } else {
                        path.append(.poet(route.author))
                    }
                }
                .font(.custom("HiraMinProN-W3", size: 16))
                .frame(minHeight: 44)
                .accessibilityHint("歌人ページを開く")
                content(route)
                Spacer(minLength: 0)
            }
        }
        .navigationTitle(route.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func content(_ route: ReadingDestination) -> some View {
        switch route {
        case .book(let id):
            ScrollView {
                VStack(spacing: 20) {
                    Text("目次").tracking(4).foregroundStyle(.secondary)
                    ForEach(Catalog.chapters[id].indices, id: \.self) { index in
                        Button { path.append(.chapter(id, index)) } label: {
                            HStack(spacing: 20) {
                                Text(String(index + 1)).foregroundStyle(.secondary)
                                Text(Catalog.chapters[id][index].title)
                                Spacer()
                                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.secondary)
                            }
                            .frame(minHeight: 48).contentShape(Rectangle())
                        }
                    }
                }
                .font(.custom("HiraMinProN-W3", size: 18))
                .padding(32)
            }
        case .poem(let id):
            Paper(verses: [Verse(parts: Catalog.poems[id].parts)], liked: $liked, reservesBarSpace: false, onReading: { _ in })
        case .sequence(let id):
            Paper(verses: Catalog.sequences[id].verses, liked: $liked, reservesBarSpace: false, onReading: { _ in })
        case .chapter(let id, let start):
            let verses = Catalog.chapters[id][start...].flatMap { chapter in
                [Verse(text: chapter.title, caption: "連作")] + chapter.verses
            }
            Paper(verses: verses, liked: $liked, reservesBarSpace: false, onReading: { _ in })
        case .poet: EmptyView()
        }
    }
}

private struct PoetPage: View {
    let author: Int
    let open: (ReadingDestination) -> Void
    @State private var form = LibraryTab.poem

    var body: some View {
        ZStack {
            ForEach(LibraryTab.forms, id: \.self) { tab in
                WorkList(form: tab, author: author, open: open)
                    .opacity(tab == form ? 1 : 0)
                    .allowsHitTesting(tab == form)
                    .accessibilityHidden(tab != form)
            }
        }
        .overlay(alignment: .bottom) {
            LibraryTabs(tabs: LibraryTab.forms, selection: $form)
                .frame(height: Paper.barHeight)
                .glassEffect(.regular, in: Capsule())
        }
    }
}

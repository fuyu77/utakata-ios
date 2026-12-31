import Foundation

enum SamplePoems {
    private static func daysAgo(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: .now)!
    }

    static let personal = [
        Poem(createdAt: daysAgo(1), body: [.text("朝刊を抜けば扉の向かうから冬の"), .ruby("街", "まち"), .text("ゆく自転車の音")]),
        Poem(createdAt: daysAgo(3), body: [.text("洗ひたるコップの底に海のある朝をふたりで遅れて起きる")]),
        Poem(createdAt: daysAgo(5), body: [.text("バスを待つ　わたしのほかにひとりゐてふたりの影に降りだした雨")]),
        Poem(createdAt: daysAgo(8), body: [.combined("12"), .text("階までのぼるあひだに空の色すこしうすくて母に会ひたい")]),
        Poem(createdAt: daysAgo(13), body: [.text("封筒の糊のかわきを待つあひだ机にひろき午後の日が差す")]),
        Poem(createdAt: daysAgo(21), body: [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")]),
        Poem(createdAt: daysAgo(27), body: [.text("春の夜の流しに伏せた茶碗からときどき水の落ちる音する")]),
        Poem(createdAt: daysAgo(34), body: [.text("夕映えにしばらく染まる白線の上だけ踏んで帰りしころよ")]),
        Poem(createdAt: daysAgo(40), body: [.text("遠くまで来たと思ふ改札にいつもの花屋の青い水桶")]),
        Poem(createdAt: daysAgo(52), body: [.text("鉛筆を削れば木の香たちのぼる手紙のはじめに書く雪のこと")])
    ]

    static let featured = [
        Verse(parts: [.text("冬の"), .ruby("駅", "えき"), .text("ひとりが海のほうを向きやがてみんなが海のほう向く")],
              publication: .init(id: 0, author: .mio, likes: 12)),
        Verse(parts: [.combined("12"), .text("月のカレンダーだけ残されて海まで見える部屋になりたり")],
              publication: .init(id: 1, author: .kozue, likes: 0)),
        Verse(parts: [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
              publication: .init(id: 2, author: .nagi, likes: 3)),
        Verse(parts: [.text("借りた本ひらけば海の砂すこし　前に借りたのもわたしだった")],
              publication: .init(id: 19, author: .library, likes: 9)),
        Verse(parts: [.text("母の字のままのわたしの名をつけて春のひかりに傘をひらいた")],
              publication: .init(id: 3, author: .aya, likes: 108)),
        Verse(parts: [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
              publication: .init(id: 4, author: .ritsu, likes: 5)),
        Verse(parts: [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
              publication: .init(id: 5, author: .tamaki, likes: 27)),
        Verse(parts: [.text("遠ざかる船を見てゐる人たちの背中をひとつづつ過ぎてゆく")],
              publication: .init(id: 6, author: .mio, likes: 1)),
        Verse(parts: [.text("海沿ひの町に時計を買ひに来て時刻を訊けば波の音する")],
              publication: .init(id: 7, author: .mio, likes: 8)),
        Verse(parts: [.text("きみのゐた椅子を窓辺に移し終へ海の広さにすこし驚く")],
              publication: .init(id: 8, author: .mio, likes: 26)),
        Verse(parts: [.text("バス停の名前にのこる造船所ひとり降りれば風ばかり吹く")],
              publication: .init(id: 9, author: .mio, likes: 4)),
        Verse(parts: [.text("まつすぐに水を引きたる跡のあり朝の埠頭に犬とわたしと")],
              publication: .init(id: 10, author: .mio, likes: 19)),
        Verse(parts: [.text("夜の海ひとつの窓を消すやうに遠くの船の灯の消えてゆく")],
              publication: .init(id: 11, author: .mio, likes: 2)),
        Verse(parts: [.text("夕立のあとの舗道をゆく人の傘の先からこぼれゆく空")],
              publication: .init(id: 12, author: .kozue, likes: 7)),
        Verse(parts: [.text("図書館の窓に映ったわたしにも栞をはさむところが見える")],
              publication: .init(id: 13, author: .aya, likes: 3)),
        Verse(parts: [.text("踏切をわたるあひだに鳴りやみて秋の虫らの声にもどりぬ")],
              publication: .init(id: 14, author: .tamaki, likes: 12)),
        Verse(parts: [.text("マフラーをほどけば髪に残りたる冬の電車のにほひがしたり")],
              publication: .init(id: 15, author: .kozue, likes: 0)),
        Verse(parts: [.text("たんぽぽの綿毛を吹いたその口でまだ言はないでほしいさよなら")],
              publication: .init(id: 16, author: .aya, likes: 5)),
        Verse(parts: [.text("かたはうの手袋だけが塀の上ひらいたままで朝を迎へる")],
              publication: .init(id: 17, author: .tamaki, likes: 2)),
        Verse(parts: [.text("金木犀どこに咲くのかわからぬまま君と歩幅のそろふ坂道")],
              publication: .init(id: 18, author: .kozue, likes: 1)),
    ]

    static let recent = Array(featured.reversed())
    static let following = recent.filter { verse in
        guard let author = verse.publication?.author else { return false }
        return author.isFollowed
    }
}

extension User {
    static let library = User(name: "海辺の小さな移動図書館で水曜日の午後だけ貸出係をしているひと", avatar: .avatarLeaf)
    static let mio = User(name: "水原 澪", avatar: .avatarSea)
    static let kozue = User(name: "小野 梢", avatar: .avatarHills)
    static let nagi = User(name: "日野 凪", avatar: .avatarSunset)
    static let aya = User(name: "佐野 文", avatar: .avatarFlower)
    static let ritsu = User(name: "冬野 律", avatar: .avatarMoon)
    static let tamaki = User(name: "木下 環", avatar: .avatarLeaf)

    var isFollowed: Bool { [Self.mio, .nagi, .ritsu].contains(self) }
}

extension Feed {
    func works<Content>(from featured: [PublishedWork<Content>]) -> [PublishedWork<Content>] {
        switch self {
        case .featured: featured
        case .recent: featured.reversed()
        case .following: featured.filter { $0.publication.author.isFollowed }
        }
    }
}

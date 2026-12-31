struct SequenceText {
    let poems: [[Poem.Part]]
}

enum SampleSequences {
    typealias Work = PublishedWork<SequenceText>

    static func works(_ feed: Feed) -> [Work] {
        switch feed {
        case .featured: featured
        case .recent: featured.reversed()
        case .following: featured.filter { $0.publication.poet.isFollowed }
        }
    }

    private static let featured = [
        Work(publication: .init(id: 1, poet: .mio, likes: 99), title: "海へ向く", content: .init(poems: [
            [.text("冬の"), .ruby("駅", "えき"), .text("　ひとりが海の方を向きやがてみんなが海の方向く")],
            [.text("ひと駅を歩いて戻る　線路からときおり海の匂ひが届く")],
            [.combined("12"), .text("番のロッカーに鍵さしたままかもめの列を目で追つてゐる")],
            [.text("遠ざかる船を見てゐる人たちの背中をひとつづつ過ぎてゆく")],
            [.text("海沿ひの町に時計を買ひに来て時刻を訊けば波の音する")],
            [.text("きみのゐた椅子を窓辺に移し終へ海の広さにすこし驚く")],
            [.text("バス停の名前にのこる造船所ひとり降りれば風ばかり吹く")],
            [.text("ふたりしてしばらく黙る　魚屋の氷を砕く音の涼しさ")],
            [.text("あの角を曲がれば家といふところまで来て海の方へ折れたり")],
            [.text("風のなか海図を畳む人の手にいくたびも島あらはれて消ゆ")],
            [.text("防波堤の端に腰掛け父の靴よりも大きくなりし靴脱ぐ")],
            [.text("夜の海ひとつの窓を消すやうに遠くの船の灯の消えてゆく")]
        ])),
        Work(publication: .init(id: 2, poet: .ritsu, likes: 0), title: "受話器の雪", content: .init(poems: [
            [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
            [.text("しづけさは白いものから降り積もる机の端の封筒にまで")]
        ])),
        Work(publication: .init(id: 3, poet: .nagi, likes: 17), title: "小雨", content: .init(poems: [
            [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
            [.text("傘の骨一本折れたまま帰る川の匂ひを連れ帰る道")]
        ])),
        Work(publication: .init(id: 4, poet: .aya, likes: 6), title: "図書館の窓に映ったわたしにも栞をはさむところが見える日の暮れどきに", content: .init(poems: [
            [.text("返却の本を抱へて坂のぼる借りた日よりも軽くなりたり")],
            [.text("図書館の窓に映ったわたしにも栞をはさむところが見える")]
        ])),
        Work(publication: .init(id: 13, poet: .library, likes: 9), title: "貸出日", content: .init(poems: [
            [.text("借りた本ひらけば海の砂すこし　前に借りたのもわたしだった")],
            [.text("返す日を鉛筆で書く　来月もこの町にいることにしておく")]
        ])),
        Work(publication: .init(id: 14, poet: .library, likes: 109), title: "水曜日の午後に一度だけ海を見に行った移動図書館の古いバスについて", content: .init(poems: [
            [.text("一冊も借りるひとのいない午後バスの扉を海へとひらく")],
            [.text("横書きの本だけ逆に傾いて海へ下ってゆく坂の道")]
        ])),
        Work(publication: .init(id: 5, poet: .mio, likes: 24), title: "埠頭", content: .init(poems: [
            [.text("まつすぐに水を引きたる跡のあり朝の埠頭に犬とわたしと")],
            [.text("舫ひ綱ほどく手つきを見てをればわが手のひらに残るざらつき")]
        ])),
        Work(publication: .init(id: 6, poet: .nagi, likes: 8), title: "団地の灯", content: .init(poems: [
            [.text("灯のともる順に家族の増えてゆく窓を数へて坂道をゆく")],
            [.text("夕飯の匂ひの違ふ踊り場をひとつひとつと上がつて帰る")]
        ])),
        Work(publication: .init(id: 7, poet: .tamaki, likes: 19), title: "秋の自転車", content: .init(poems: [
            [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
            [.text("踏切をわたるあひだに鳴りやみて秋の虫らの声にもどりぬ")]
        ])),
        Work(publication: .init(id: 8, poet: .ritsu, likes: 3), title: "冬の朝", content: .init(poems: [
            [.text("窓の霜ひとさし指で拭つたら向かひの窓もまあるく晴れた")],
            [.text("すれ違ふ人の吐息とわたくしの吐息ひとつになる朝の橋")]
        ])),
        Work(publication: .init(id: 9, poet: .mio, likes: 31), title: "岬まで", content: .init(poems: [
            [.text("岬まで五キロといふ標識の足もとに咲く花を知らない")],
            [.text("ほぐれゆく雲をかぞへて坂道のいちばん高いところにふたり")]
        ])),
        Work(publication: .init(id: 10, poet: .ritsu, likes: 10), title: "夜汽車", content: .init(poems: [
            [.text("雪原をゆく夜汽車には向かひ合ふ人の数だけ小窓がともる")],
            [.text("明け方の駅に降りれば新聞を束ねた紐の青がまぶしい")]
        ])),
        Work(publication: .init(id: 11, poet: .nagi, likes: 7), title: "川の名前", content: .init(poems: [
            [.text("橋ごとに川の名前をたしかめるきみと暮らした町を離れて")],
            [.text("川下にひらける空の大きさをそのまま写す水たまりあり")]
        ])),
        Work(publication: .init(id: 12, poet: .mio, likes: 4), title: "航路", content: .init(poems: [
            [.text("あたらしい航路を赤で引き直す壁の地図には画鋲の穴が")],
            [.text("春の船しづかに岸を離れゆき手を振るひとのひとつに戻る")]
        ]))
    ]
}

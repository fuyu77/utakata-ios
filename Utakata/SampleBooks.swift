enum SampleBooks {
    typealias Work = PublishedWork<[PublishedEntry]>

    static func works(_ feed: Feed) -> [Work] {
        feed.works(from: featured)
    }

    private static let featured = [
        Work(publication: .init(id: 1, poet: .mio, likes: 99), title: "海の時刻", content: [
            .sequence("海へ向く", [
                [.text("海沿ひの町に時計を買ひに来て時刻を訊けば波の音する")],
                [.text("冬の"), .ruby("駅", "えき"), .text("　ひとりが海の方を向きやがてみんなが海の方向く")],
                [.combined("12"), .text("番のロッカーに鍵さしたままかもめの列を目で追つてゐる")],
                [.text("ひと駅を歩いて戻る　線路からときおり海の匂ひが届く")],
                [.text("きみのゐた椅子を窓辺に移し終へ海の広さにすこし驚く")],
                [.text("遠ざかる船を見てゐる人たちの背中をひとつづつ過ぎてゆく")],
                [.text("バス停の名前にのこる造船所ひとり降りれば風ばかり吹く")],
                [.text("夜の海ひとつの窓を消すやうに遠くの船の灯の消えてゆく")]
            ]),
            .prose(Prose(text: """
                　この町に時計屋は一軒しかない。
                　駅からまっすぐ海のほうへ歩く。坂の終わりで振り向くと、今しがた降りた電車の屋根だけが見える。

                　子どものころは父とふたりでその店に通った。父の腕時計はよく止まった。店のおじさんは窓際に置いた小さな丸椅子を私にすすめ、奥へ引っこんでしまう。ガラスの向こうでは、秒針が少しずつずれて回っている。
                　いちばん大きな時計を選び、長い針が十二を指すまで息をひそめて待った。やがて鳴りだす鐘の、一つ目と二つ目のあいだを波が埋めた。

                　久しぶりに店を訪ねると、窓際にはやはりあの丸椅子があった。腰をおろして初めて、海の見えない高さに窓があることに気づいた。私がずっと海だと思っていたのは、通りを挟んだ向かいの家の青い瓦だった。
                　包んでもらった時計を胸に抱えて店を出る。一本先の路地を曲がると、今度こそ海が見えた。
                """)),
            .sequence("埠頭", [
                [.text("舫ひ綱ほどく手つきを見てをればわが手のひらに残るざらつき")],
                [.text("まつすぐに水を引きたる跡のあり朝の埠頭に犬とわたしと")]
            ]),
            .prose(Prose(title: "あとがき", text: "　父の時計は今も朝になると少しだけ遅れている。\n　この本を、あの坂をいっしょに歩いた父に。"))
        ]),
        Work(publication: .init(id: 2, poet: .ritsu, likes: 0), title: "雪の届く町", content: [
            .sequence("受話器", [
                [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
                [.text("ほどけゆく雪のかたちを見てゐたり受話器を置いた手のひらの上")]
            ]),
            .prose(Prose(text: "　窓辺の椅子を北に向けた。雪が降るときだけ、ここに座る。"))
        ]),
        Work(publication: .init(id: 3, poet: .nagi, likes: 24), title: "灯る順番", content: [
            .sequence("夕景", [
                [.text("灯のともる順に家族の増えてゆく窓を数へて坂道をゆく")],
                [.text("夕飯の匂ひの違ふ踊り場をひとつひとつと上がつて帰る")]
            ]),
            .prose(Prose(text: "　四階までの階段を、母はいつも一段飛ばしで上がった。"))
        ]),
        Work(publication: .init(id: 4, poet: .aya, likes: 16), title: "読みかけの本を伏せたまま春の午後を出てゆく", content: [
            .sequence("栞", [
                [.text("図書館の窓に映ったわたしにも栞をはさむところが見える")],
                [.text("ページからこぼれた花の名をさがすためにまた一冊の本ひらく")]
            ]),
            .prose(Prose(text: "　貸出カードの最後の欄に、見覚えのある名前があった。"))
        ]),
        Work(publication: .init(id: 5, poet: .mio, likes: 7), title: "岬の家", content: [
            .sequence("灯台", [
                [.text("岬まで五キロといふ標識の足もとに咲く花を知らない")],
                [.text("ひと晩を灯台の灯に撫でられて庭の草木は雨を待ちをり")]
            ]),
            .prose(Prose(text: "　風が強くなると、家のどこかで笛が鳴る。"))
        ]),
        Work(publication: .init(id: 6, poet: .ritsu, likes: 31), title: "朝の橋", content: [
            .sequence("息", [
                [.text("すれ違ふ人の吐息とわたくしの吐息ひとつになる朝の橋")],
                [.text("凍りつく橋の手すりにてのひらを置いて昨日のわたしを思ふ")]
            ]),
            .prose(Prose(text: "　橋を渡るときだけ手袋を外す癖がある。"))
        ]),
        Work(publication: .init(id: 7, poet: .nagi, likes: 4), title: "橋から橋へ", content: [
            .sequence("水際", [
                [.text("橋ごとに川の名前をたしかめるきみと暮らした町を離れて")],
                [.text("川下にひらける空の大きさをそのまま写す水たまりあり")]
            ]),
            .prose(Prose(text: "　川の両岸で町の呼び名が変わる。"))
        ]),
        Work(publication: .init(id: 8, poet: .tamaki, likes: 12), title: "車輪の影", content: [
            .sequence("秋の川", [
                [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
                [.text("遠くから来た自転車の鈴の音がいつまでも耳のうしろに残る")]
            ]),
            .prose(Prose(text: "　あのころは川沿いの道に街灯がひとつもなかった。"))
        ]),
        Work(publication: .init(id: 9, poet: .mio, likes: 8), title: "港の地図", content: [
            .sequence("航路", [
                [.text("あたらしい航路を赤で引き直す壁の地図には画鋲の穴が")],
                [.text("春の船しづかに岸を離れゆき手を振るひとのひとつに戻る")]
            ]),
            .prose(Prose(text: "　船の名を覚えるたびに地図を開いた。"))
        ]),
        Work(publication: .init(id: 10, poet: .ritsu, likes: 19), title: "夜を渡る", content: [
            .sequence("始発", [
                [.text("雪原をゆく夜汽車には向かひ合ふ人の数だけ小窓がともる")],
                [.text("明け方の駅に降りれば新聞を束ねた紐の青がまぶしい")]
            ]),
            .prose(Prose(text: "　窓ガラスに額をつけて眠った。"))
        ]),
        Work(publication: .init(id: 11, poet: .nagi, likes: 5), title: "雨の庭", content: [
            .sequence("小雨", [
                [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
                [.text("植木鉢並ぶベランダひとつづつ雨を迎へる音の異なる")]
            ]),
            .prose(Prose(text: "　二階から見下ろす庭の真ん中に、古い井戸があった。"))
        ]),
        Work(publication: .init(id: 12, poet: .mio, likes: 0), title: "夏の船室", content: [
            .sequence("波音", [
                [.text("枕辺の丸い小窓をときどきに魚のやうに過ぎてゆく雲")],
                [.text("遠ざかる陸の明かりを追ひながら眠る子の手のなかの貝殻")]
            ]),
            .prose(Prose(text: "　夜の船には潮の匂いがしない。"))
        ]),
    ]
}

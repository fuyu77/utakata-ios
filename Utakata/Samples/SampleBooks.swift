import Foundation

enum SampleBooks {
    static let featured = [
        PublishedBook(publication: .init(id: 1, author: .mio, likes: 99, daysAgo: 30), title: "海の時刻", entries: SampleSeaTime.entries),
        PublishedBook(publication: .init(id: 2, author: .ritsu, likes: 0, daysAgo: 29), title: "雪の届く町", entries: [
            .sequence("受話器", [
                [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
                [.text("ほどけゆく雪のかたちを見てゐたり受話器を置いた手のひらの上")]
            ]),
            .prose(Prose(text: "　窓辺の椅子を北に向けた。雪が降るときだけ、ここに座る。"))
        ]),
        PublishedBook(publication: .init(id: 3, author: .nagi, likes: 24, daysAgo: 28), title: "灯る順番", entries: [
            .sequence("夕景", [
                [.text("灯のともる順に家族の増えてゆく窓を数へて坂道をゆく")],
                [.text("夕飯の匂ひの違ふ踊り場をひとつひとつと上がつて帰る")]
            ]),
            .prose(Prose(text: "　四階までの階段を、母はいつも一段飛ばしで上がった。"))
        ]),
        PublishedBook(publication: .init(id: 4, author: .aya, likes: 16, daysAgo: 27), title: "読みかけの本を伏せたまま春の午後を出てゆくときに思い出してほしいこと", entries: [
            .sequence("栞", [
                [.text("図書館の窓に映ったわたしにも栞をはさむところが見える")],
                [.text("ページからこぼれた花の名をさがすためにまた一冊の本ひらく")]
            ]),
            .prose(Prose(text: "　貸出カードの最後の欄に、見覚えのある名前があった。"))
        ]),
        PublishedBook(publication: .init(id: 13, author: .library, likes: 9, daysAgo: 26), title: "返却口", entries: [
            .sequence("貸出日", [
                [.text("返す日を鉛筆で書く　来月もこの町にいることにしておく")],
                [.text("借りた本ひらけば海の砂すこし　前に借りたのもわたしだった")]
            ]),
            .prose(Prose(text: "　利用カードの端が、しおりのように擦り切れている。"))
        ]),
        PublishedBook(publication: .init(id: 14, author: .library, likes: 1024, daysAgo: 25), title: "終点で折り返したバスがもう一度わたしの前を通り過ぎるまでの短い夏休み", entries: [
            .sequence("水曜日の午後に一度だけ海を見に行った移動図書館の古いバスについて", [
                [.text("横書きの本だけ逆に傾いて海へ下ってゆく坂の道")],
                [.text("一冊も借りるひとのいない午後バスの扉を海へとひらく")]
            ]),
            .prose(Prose(text: "　八月最後の水曜日、いつもの広場で鍵を返した。"))
        ]),
        PublishedBook(publication: .init(id: 5, author: .mio, likes: 7, daysAgo: 24), title: "岬の家", entries: [
            .sequence("灯台", [
                [.text("岬まで五キロといふ標識の足もとに咲く花を知らない")],
                [.text("ひと晩を灯台の灯に撫でられて庭の草木は雨を待ちをり")]
            ]),
            .prose(Prose(text: "　風が強くなると、家のどこかで笛が鳴る。"))
        ]),
        PublishedBook(publication: .init(id: 6, author: .ritsu, likes: 31, daysAgo: 23), title: "朝の橋", entries: [
            .sequence("息", [
                [.text("すれ違ふ人の吐息とわたくしの吐息ひとつになる朝の橋")],
                [.text("凍りつく橋の手すりにてのひらを置いて昨日のわたしを思ふ")]
            ]),
            .prose(Prose(text: "　橋を渡るときだけ手袋を外す癖がある。"))
        ]),
        PublishedBook(publication: .init(id: 7, author: .nagi, likes: 4, daysAgo: 22), title: "橋から橋へ", entries: [
            .sequence("水際", [
                [.text("橋ごとに川の名前をたしかめるきみと暮らした町を離れて")],
                [.text("川下にひらける空の大きさをそのまま写す水たまりあり")]
            ]),
            .prose(Prose(text: "　川の両岸で町の呼び名が変わる。"))
        ]),
        PublishedBook(publication: .init(id: 8, author: .tamaki, likes: 12, daysAgo: 21), title: "車輪の影", entries: [
            .sequence("秋の川", [
                [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
                [.text("遠くから来た自転車の鈴の音がいつまでも耳のうしろに残る")]
            ]),
            .prose(Prose(text: "　あのころは川沿いの道に街灯がひとつもなかった。"))
        ]),
        PublishedBook(publication: .init(id: 9, author: .mio, likes: 8, daysAgo: 20), title: "港の地図", entries: [
            .sequence("航路", [
                [.text("あたらしい航路を赤で引き直す壁の地図には画鋲の穴が")],
                [.text("春の船しづかに岸を離れゆき手を振るひとのひとつに戻る")]
            ]),
            .prose(Prose(text: "　船の名を覚えるたびに地図を開いた。"))
        ]),
        PublishedBook(publication: .init(id: 10, author: .ritsu, likes: 19, daysAgo: 19), title: "夜を渡る", entries: [
            .sequence("始発", [
                [.text("雪原をゆく夜汽車には向かひ合ふ人の数だけ小窓がともる")],
                [.text("明け方の駅に降りれば新聞を束ねた紐の青がまぶしい")]
            ]),
            .prose(Prose(text: "　窓ガラスに額をつけて眠った。"))
        ]),
        PublishedBook(publication: .init(id: 11, author: .nagi, likes: 5, daysAgo: 18), title: "雨の庭", entries: [
            .sequence("小雨", [
                [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
                [.text("植木鉢並ぶベランダひとつづつ雨を迎へる音の異なる")]
            ]),
            .prose(Prose(text: "　二階から見下ろす庭の真ん中に、古い井戸があった。"))
        ]),
        PublishedBook(publication: .init(id: 12, author: .mio, likes: 0, daysAgo: 17), title: "夏の船室", entries: [
            .sequence("波音", [
                [.text("枕辺の丸い小窓をときどきに魚のやうに過ぎてゆく雲")],
                [.text("遠ざかる陸の明かりを追ひながら眠る子の手のなかの貝殻")]
            ]),
            .prose(Prose(text: "　夜の船には潮の匂いがしない。"))
        ]),
        PublishedBook(publication: .init(id: 15, author: .mio, likes: 3, daysAgo: 16), title: "海からの手紙", entries: [
            .sequence("風の庭", [
                [.text("庭石に耳あてて聞く波の音いつかこの家も船になるのか")],
                [.text("雨あとの物干し竿にひとつずつ小さな海を吊るして眠る")]
            ])
        ]),
        PublishedBook(publication: .init(id: 16, author: .mio, likes: 15, daysAgo: 15), title: "市場の朝", entries: [
            .sequence("魚の眼", [
                [.text("競りの声途切れて魚の目のなかをひとつの雲がゆっくり通る")],
                [.text("氷ごと秤にのせる銀の背を指で押さえて父は笑った")]
            ])
        ]),
        PublishedBook(publication: .init(id: 17, author: .mio, likes: 27, daysAgo: 14), title: "坂道の向こう", entries: [
            .sequence("夏の道", [
                [.text("白線を塗りなおしたる坂の上やがて真昼の船があらわる")],
                [.text("登りきるまでをひと息　青信号海へつづいていると思った")]
            ])
        ]),
        PublishedBook(publication: .init(id: 18, author: .mio, likes: 39, daysAgo: 13), title: "誰もいない午後の待合室に降る光について", entries: [
            .sequence("待合室", [
                [.text("帆をたたむように新聞折る人の隣に座る最後のひとり")],
                [.text("待ち人の来ない夕べを海鳥が空いた椅子から空いた椅子へ")]
            ])
        ]),
        PublishedBook(publication: .init(id: 19, author: .mio, likes: 51, daysAgo: 12), title: "遠い灯", entries: [
            .sequence("灯を運ぶ", [
                [.text("冬の桟橋はじからはじまで歩くとき片側だけに風があたるね")],
                [.text("掌に包んだ缶のあたたかさ船の灯りを数え終わるまで")]
            ])
        ]),
        PublishedBook(publication: .init(id: 20, author: .mio, likes: 63, daysAgo: 11), title: "小舟の郵便局", entries: [
            .sequence("切手", [
                [.text("島宛の手紙はいつも軽すぎて切手の海を一枚足した")],
                [.text("岸壁に自転車ならぶ日曜日沖から届く子供らの声")]
            ])
        ]),
        PublishedBook(publication: .init(id: 21, author: .yui, likes: 75, daysAgo: 10), title: "葦の舟", entries: [
            .sequence("葦", [
                [.text("葦原をひらいて風のゆくさきに列車の窓がひかりはじめる")],
                [.text("川べりの道を歩けば靴底の小石ひとつが秋を刻んだ")]
            ])
        ])
    ]
}

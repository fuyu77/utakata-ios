import Foundation

enum SampleSequences {
    static let featured = [
        PublishedSequence(publication: .init(id: 1, author: .mio, likes: 99, daysAgo: 30), title: "海へ向く", poems: [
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
        ]),
        PublishedSequence(publication: .init(id: 2, author: .ritsu, likes: 0, daysAgo: 29), title: "受話器の雪", poems: [
            [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
            [.text("しづけさは白いものから降り積もる机の端の封筒にまで")]
        ]),
        PublishedSequence(publication: .init(id: 3, author: .nagi, likes: 17, daysAgo: 28), title: "小雨", poems: [
            [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
            [.text("傘の骨一本折れたまま帰る川の匂ひを連れ帰る道")]
        ]),
        PublishedSequence(publication: .init(id: 4, author: .aya, likes: 6, daysAgo: 27), title: "図書館の窓に映ったわたしにも栞をはさむところが見える日の暮れどきに", poems: [
            [.text("返却の本を抱へて坂のぼる借りた日よりも軽くなりたり")],
            [.text("図書館の窓に映ったわたしにも栞をはさむところが見える")]
        ]),
        PublishedSequence(publication: .init(id: 13, author: .library, likes: 9, daysAgo: 26), title: "貸出日", poems: [
            [.text("借りた本ひらけば海の砂すこし　前に借りたのもわたしだった")],
            [.text("返す日を鉛筆で書く　来月もこの町にいることにしておく")]
        ]),
        PublishedSequence(publication: .init(id: 14, author: .library, likes: 109, daysAgo: 25), title: "水曜日の午後に一度だけ海を見に行った移動図書館の古いバスについて", poems: [
            [.text("一冊も借りるひとのいない午後バスの扉を海へとひらく")],
            [.text("横書きの本だけ逆に傾いて海へ下ってゆく坂の道")]
        ]),
        PublishedSequence(publication: .init(id: 5, author: .mio, likes: 24, daysAgo: 24), title: "埠頭", poems: [
            [.text("まつすぐに水を引きたる跡のあり朝の埠頭に犬とわたしと")],
            [.text("舫ひ綱ほどく手つきを見てをればわが手のひらに残るざらつき")]
        ]),
        PublishedSequence(publication: .init(id: 6, author: .nagi, likes: 8, daysAgo: 23), title: "団地の灯", poems: [
            [.text("灯のともる順に家族の増えてゆく窓を数へて坂道をゆく")],
            [.text("夕飯の匂ひの違ふ踊り場をひとつひとつと上がつて帰る")]
        ]),
        PublishedSequence(publication: .init(id: 7, author: .tamaki, likes: 19, daysAgo: 22), title: "秋の自転車", poems: [
            [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
            [.text("踏切をわたるあひだに鳴りやみて秋の虫らの声にもどりぬ")]
        ]),
        PublishedSequence(publication: .init(id: 8, author: .ritsu, likes: 3, daysAgo: 21), title: "冬の朝", poems: [
            [.text("窓の霜ひとさし指で拭つたら向かひの窓もまあるく晴れた")],
            [.text("すれ違ふ人の吐息とわたくしの吐息ひとつになる朝の橋")]
        ]),
        PublishedSequence(publication: .init(id: 9, author: .mio, likes: 31, daysAgo: 20), title: "岬まで", poems: [
            [.text("岬まで五キロといふ標識の足もとに咲く花を知らない")],
            [.text("ほぐれゆく雲をかぞへて坂道のいちばん高いところにふたり")]
        ]),
        PublishedSequence(publication: .init(id: 10, author: .ritsu, likes: 10, daysAgo: 19), title: "夜汽車", poems: [
            [.text("雪原をゆく夜汽車には向かひ合ふ人の数だけ小窓がともる")],
            [.text("明け方の駅に降りれば新聞を束ねた紐の青がまぶしい")]
        ]),
        PublishedSequence(publication: .init(id: 11, author: .nagi, likes: 7, daysAgo: 18), title: "川の名前", poems: [
            [.text("橋ごとに川の名前をたしかめるきみと暮らした町を離れて")],
            [.text("川下にひらける空の大きさをそのまま写す水たまりあり")]
        ]),
        PublishedSequence(publication: .init(id: 12, author: .mio, likes: 4, daysAgo: 17), title: "航路", poems: [
            [.text("あたらしい航路を赤で引き直す壁の地図には画鋲の穴が")],
            [.text("春の船しづかに岸を離れゆき手を振るひとのひとつに戻る")]
        ]),
        PublishedSequence(publication: .init(id: 15, author: .mio, likes: 3, daysAgo: 16), title: "潮の庭", poems: [
            [.text("庭石に耳あてて聞く波の音いつかこの家も船になるのか")],
            [.text("雨あとの物干し竿にひとつずつ小さな海を吊るして眠る")]
        ]),
        PublishedSequence(publication: .init(id: 16, author: .mio, likes: 15, daysAgo: 15), title: "朝市", poems: [
            [.text("競りの声途切れて魚の目のなかをひとつの雲がゆっくり通る")],
            [.text("氷ごと秤にのせる銀の背を指で押さえて父は笑った")]
        ]),
        PublishedSequence(publication: .init(id: 17, author: .mio, likes: 27, daysAgo: 14), title: "白い線", poems: [
            [.text("白線を塗りなおしたる坂の上やがて真昼の船があらわる")],
            [.text("登りきるまでをひと息　青信号海へつづいていると思った")]
        ]),
        PublishedSequence(publication: .init(id: 18, author: .mio, likes: 39, daysAgo: 13), title: "波止場の椅子", poems: [
            [.text("帆をたたむように新聞折る人の隣に座る最後のひとり")],
            [.text("待ち人の来ない夕べを海鳥が空いた椅子から空いた椅子へ")]
        ]),
        PublishedSequence(publication: .init(id: 19, author: .mio, likes: 51, daysAgo: 12), title: "冬の桟橋", poems: [
            [.text("冬の桟橋はじからはじまで歩くとき片側だけに風があたるね")],
            [.text("掌に包んだ缶のあたたかさ船の灯りを数え終わるまで")]
        ]),
        PublishedSequence(publication: .init(id: 20, author: .mio, likes: 63, daysAgo: 11), title: "島便り", poems: [
            [.text("島宛の手紙はいつも軽すぎて切手の海を一枚足した")],
            [.text("岸壁に自転車ならぶ日曜日沖から届く子供らの声")]
        ]),
        PublishedSequence(publication: .init(id: 21, author: .yui, likes: 75, daysAgo: 10), title: "川のほとり", poems: [
            [.text("葦原をひらいて風のゆくさきに列車の窓がひかりはじめる")],
            [.text("川べりの道を歩けば靴底の小石ひとつが秋を刻んだ")]
        ])
    ]
}

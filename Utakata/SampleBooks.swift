import Foundation

enum SampleBooks {
    typealias Work = PublishedWork<[PublishedEntry]>

    static let featured = [
        Work(publication: .init(id: 1, author: .mio, likes: 99, daysAgo: 30), title: "海の時刻", content: SampleSeaTime.entries),
        Work(publication: .init(id: 2, author: .ritsu, likes: 0, daysAgo: 29), title: "雪の届く町", content: [
            .sequence("受話器", [
                [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")],
                [.text("ほどけゆく雪のかたちを見てゐたり受話器を置いた手のひらの上")]
            ]),
            .prose(Prose(text: "　窓辺の椅子を北に向けた。雪が降るときだけ、ここに座る。"))
        ]),
        Work(publication: .init(id: 3, author: .nagi, likes: 24, daysAgo: 28), title: "灯る順番", content: [
            .sequence("夕景", [
                [.text("灯のともる順に家族の増えてゆく窓を数へて坂道をゆく")],
                [.text("夕飯の匂ひの違ふ踊り場をひとつひとつと上がつて帰る")]
            ]),
            .prose(Prose(text: "　四階までの階段を、母はいつも一段飛ばしで上がった。"))
        ]),
        Work(publication: .init(id: 4, author: .aya, likes: 16, daysAgo: 27), title: "読みかけの本を伏せたまま春の午後を出てゆくときに思い出してほしいこと", content: [
            .sequence("栞", [
                [.text("図書館の窓に映ったわたしにも栞をはさむところが見える")],
                [.text("ページからこぼれた花の名をさがすためにまた一冊の本ひらく")]
            ]),
            .prose(Prose(text: "　貸出カードの最後の欄に、見覚えのある名前があった。"))
        ]),
        Work(publication: .init(id: 13, author: .library, likes: 9, daysAgo: 26), title: "返却口", content: [
            .sequence("貸出日", [
                [.text("返す日を鉛筆で書く　来月もこの町にいることにしておく")],
                [.text("借りた本ひらけば海の砂すこし　前に借りたのもわたしだった")]
            ]),
            .prose(Prose(text: "　利用カードの端が、しおりのように擦り切れている。"))
        ]),
        Work(publication: .init(id: 14, author: .library, likes: 1024, daysAgo: 25), title: "終点で折り返したバスがもう一度わたしの前を通り過ぎるまでの短い夏休み", content: [
            .sequence("水曜日の午後に一度だけ海を見に行った移動図書館の古いバスについて", [
                [.text("横書きの本だけ逆に傾いて海へ下ってゆく坂の道")],
                [.text("一冊も借りるひとのいない午後バスの扉を海へとひらく")]
            ]),
            .prose(Prose(text: "　八月最後の水曜日、いつもの広場で鍵を返した。"))
        ]),
        Work(publication: .init(id: 5, author: .mio, likes: 7, daysAgo: 24), title: "岬の家", content: [
            .sequence("灯台", [
                [.text("岬まで五キロといふ標識の足もとに咲く花を知らない")],
                [.text("ひと晩を灯台の灯に撫でられて庭の草木は雨を待ちをり")]
            ]),
            .prose(Prose(text: "　風が強くなると、家のどこかで笛が鳴る。"))
        ]),
        Work(publication: .init(id: 6, author: .ritsu, likes: 31, daysAgo: 23), title: "朝の橋", content: [
            .sequence("息", [
                [.text("すれ違ふ人の吐息とわたくしの吐息ひとつになる朝の橋")],
                [.text("凍りつく橋の手すりにてのひらを置いて昨日のわたしを思ふ")]
            ]),
            .prose(Prose(text: "　橋を渡るときだけ手袋を外す癖がある。"))
        ]),
        Work(publication: .init(id: 7, author: .nagi, likes: 4, daysAgo: 22), title: "橋から橋へ", content: [
            .sequence("水際", [
                [.text("橋ごとに川の名前をたしかめるきみと暮らした町を離れて")],
                [.text("川下にひらける空の大きさをそのまま写す水たまりあり")]
            ]),
            .prose(Prose(text: "　川の両岸で町の呼び名が変わる。"))
        ]),
        Work(publication: .init(id: 8, author: .tamaki, likes: 12, daysAgo: 21), title: "車輪の影", content: [
            .sequence("秋の川", [
                [.text("自転車の籠の底から砂の出る九月の終りを川まで歩く")],
                [.text("遠くから来た自転車の鈴の音がいつまでも耳のうしろに残る")]
            ]),
            .prose(Prose(text: "　あのころは川沿いの道に街灯がひとつもなかった。"))
        ]),
        Work(publication: .init(id: 9, author: .mio, likes: 8, daysAgo: 20), title: "港の地図", content: [
            .sequence("航路", [
                [.text("あたらしい航路を赤で引き直す壁の地図には画鋲の穴が")],
                [.text("春の船しづかに岸を離れゆき手を振るひとのひとつに戻る")]
            ]),
            .prose(Prose(text: "　船の名を覚えるたびに地図を開いた。"))
        ]),
        Work(publication: .init(id: 10, author: .ritsu, likes: 19, daysAgo: 19), title: "夜を渡る", content: [
            .sequence("始発", [
                [.text("雪原をゆく夜汽車には向かひ合ふ人の数だけ小窓がともる")],
                [.text("明け方の駅に降りれば新聞を束ねた紐の青がまぶしい")]
            ]),
            .prose(Prose(text: "　窓ガラスに額をつけて眠った。"))
        ]),
        Work(publication: .init(id: 11, author: .nagi, likes: 5, daysAgo: 18), title: "雨の庭", content: [
            .sequence("小雨", [
                [.text("ゆうぐれの団地のどこかで卵割る　音がしたかと思えば小雨")],
                [.text("植木鉢並ぶベランダひとつづつ雨を迎へる音の異なる")]
            ]),
            .prose(Prose(text: "　二階から見下ろす庭の真ん中に、古い井戸があった。"))
        ]),
        Work(publication: .init(id: 12, author: .mio, likes: 0, daysAgo: 17), title: "夏の船室", content: [
            .sequence("波音", [
                [.text("枕辺の丸い小窓をときどきに魚のやうに過ぎてゆく雲")],
                [.text("遠ざかる陸の明かりを追ひながら眠る子の手のなかの貝殻")]
            ]),
            .prose(Prose(text: "　夜の船には潮の匂いがしない。"))
        ]),
    ]
}

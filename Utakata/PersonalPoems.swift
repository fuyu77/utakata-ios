import SwiftUI

struct Poem: Identifiable {
    let id = UUID()
    var body: [Verse.Part]
    var alternatives: [[Verse.Part]] = []
}

extension Poem {
    static let samples = [
        Poem(body: [.text("朝刊を抜けば扉の向かうから冬の"), .ruby("街", "まち"), .text("ゆく自転車の音")]),
        Poem(
            body: [.text("洗ひたるコップの底に海のある朝をふたりで遅れて起きる")],
            alternatives: [
                [.text("洗ひたるグラスの底にまだ海があるから水をそそがずにゐる")],
                [.text("コップの底に小さき海を残したる朝をふたりで遅れて起きる")]
            ]
        ),
        Poem(body: [.text("バスを待つ　わたしのほかにひとりゐてふたりの影に降りだした雨")]),
        Poem(body: [.combined("12"), .text("階までのぼるあひだに空の色すこしうすくて母に会ひたい")]),
        Poem(body: [.text("封筒の糊のかわきを待つあひだ机にひろき午後の日が差す")]),
        Poem(body: [.text("雪の日の電話のむこう側にまで雪が降ること言ひあひてゐる　受話器を置いてもしばらくは耳の奥に降りつづく雪")]),
        Poem(body: [.text("春の夜の流しに伏せた茶碗からときどき水の落ちる音する")]),
        Poem(body: [.text("夕映えにしばらく染まる白線の上だけ踏んで帰りしころよ")]),
        Poem(body: [.text("遠くまで来たと思ふ改札にいつもの花屋の青い水桶")]),
        Poem(body: [.text("鉛筆を削れば木の香たちのぼる手紙のはじめに書く雪のこと")])
    ]
}

struct PersonalPoems: View {
    let poems: [Poem]
    let compose: () -> Void

    var body: some View {
        Group {
            if poems.isEmpty {
                Button("最初の一首を書く", action: compose)
                    .font(.custom("HiraMinProN-W3", size: 18))
                    .tracking(2)
                    .frame(minHeight: 44)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let verses = poems.map { Verse(parts: $0.body) }
                Paper(verses: verses, liked: .constant([]), barOverlap: 0) { _ in }
            }
        }
        // 常に表示する作歌ボタンの上までを、縦送りできる紙面とする。
        .padding(.bottom, Paper.barHeight)
    }
}

struct NewPoemSheet: View {
    let add: (Poem) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .font(.custom("HiraMinProN-W3", size: 19))
                .lineSpacing(10).padding()
                .focused($focused)
                .onAppear { focused = true }
                .navigationTitle("新規作成（終了時に消去）")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("追加") {
                            add(Poem(body: [.text(text)]))
                            dismiss()
                        }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
        }
        .interactiveDismissDisabled()
    }
}

import SwiftUI

@main
struct UtakataApp: App {
    var body: some Scene {
        WindowGroup { Library() }
    }
}

enum Page: String, CaseIterable {
    case featured = "おすすめ", recent = "新着", drafts = "下書き", sequence = "連作"
}

struct Library: View {
    @State private var page = Page.featured
    @State private var authorDisplay = AuthorDisplay.image
    @State private var likeDisplay = LikeDisplay.count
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

    private var verses: [Verse] {
        switch page {
        case .drafts:
            return drafts.indices.reversed().map { Verse(text: drafts[$0], caption: "第\($0 + 1)稿") }
        case .sequence:
            return order.enumerated().map { Verse(parts: poems[$0.element], caption: String($0.offset + 1)) }
        case .featured, .recent:
            let ids = page == .featured ? Array(poems.indices) : Array(poems.indices.reversed())
            return ids.map { id in
                let poet = id < poets.count ? poets[id] : poets[0]
                return Verse(parts: poems[id], publication: .init(id: id, poet: poet, likes: likeCounts[id]))
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Paper(verses: verses, authorDisplay: authorDisplay, likeDisplay: likeDisplay)
            HStack {
                Button("目次", systemImage: "line.3.horizontal") { contents = true }
                    .labelStyle(.iconOnly).frame(width: 44, height: 44)
                Spacer()
                switch page {
                case .drafts:
                    Button("別案") { edit(drafts.last ?? "") }
                case .sequence:
                    Button("構成") { arranging = true }
                default:
                    Button("下書き", systemImage: "square.and.pencil") { page = .drafts }
                        .labelStyle(.iconOnly).frame(width: 44, height: 44)
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 48)
            .overlay {
                Text(page == .sequence ? title : page.rawValue)
                    .font(.custom("HiraMinProN-W3", size: 16))
                    .tracking(2).lineLimit(1).padding(.horizontal, 72)
            }
        }
        .tint(.primary)
        .preferredColorScheme(page == .featured || page == .recent ? .light : nil)
        .sheet(isPresented: $contents) {
            NavigationStack {
                List {
                    Section("読む") { links([.featured, .recent]) }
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

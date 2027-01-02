import Foundation

extension Sharing {
    static func sample() -> Sharing {
        Sharing(poems: SamplePoems.featured, sequences: SampleSequences.featured,
                books: SampleBooks.featured, following: [User.mio.id, User.nagi.id, User.ritsu.id])
    }
}

extension User {
    static let library = User(id: 1, name: "海辺の小さな移動図書館で水曜日の午後だけ貸出係をしているひと", avatar: .avatarLeaf)
    static let mio = User(id: 2, name: "水原 澪", avatar: .avatarSea)
    static let kozue = User(id: 3, name: "小野 梢", avatar: .avatarHills)
    static let nagi = User(id: 4, name: "日野 凪", avatar: .avatarSunset)
    static let aya = User(id: 5, name: "佐野 文", avatar: .avatarFlower)
    static let ritsu = User(id: 6, name: "冬野 律", avatar: .avatarMoon)
    static let tamaki = User(id: 7, name: "木下 環", avatar: .avatarLeaf)
}

extension Publication {
    init(id: Int, author: User, likes: Int, daysAgo: Int) {
        self.init(id: id, author: author, likes: likes,
                  publishedAt: .now.addingTimeInterval(-Double(daysAgo) * 86400))
    }
}

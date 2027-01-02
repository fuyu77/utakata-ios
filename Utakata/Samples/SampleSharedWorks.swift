import Foundation

private extension Publications {
    init(sample works: [Work]) {
        self.init(works: works, featuredIDs: works.map(\.id))
    }
}

extension SharedWorks {
    static func sample() -> SharedWorks {
        SharedWorks(poems: .init(sample: SamplePoems.featured), sequences: .init(sample: SampleSequences.featured),
                books: .init(sample: SampleBooks.featured), viewerID: User.tamaki.id,
                following: [User.mio.id, User.nagi.id, User.ritsu.id])
    }
}

extension User {
    static let yui = User(id: 8, name: "藤野 結", avatar: .avatarFlower, followingCount: 18, otherFollowers: 12)
    static let library = User(id: 1, name: "海辺の小さな移動図書館で水曜日の午後だけ貸出係をしているひと", avatar: .avatarLeaf,
        bio: "移動図書館で働いています。\n水曜日、海の見える広場にて。", followingCount: 15, otherFollowers: 60)
    static let mio = User(id: 2, name: "水原 澪", avatar: .avatarSea,
        bio: "海沿いの町で短歌を書いています。\n\n朝の港、船を待つ人たち、かつて駅だった場所。\n暮らしのそばにある風景を少しずつ詠んでいます。\n\n連作を中心に、折々の文章とともに歌集にもまとめています。", x: "mio_minato", followingCount: 32, otherFollowers: 185)
    static let kozue = User(id: 3, name: "小野 梢", avatar: .avatarHills,
        bio: "草木と暮らしの記録。", followingCount: 8, otherFollowers: 15)
    static let nagi = User(id: 4, name: "日野 凪", avatar: .avatarSunset,
        followingCount: 21, otherFollowers: 18)
    static let aya = User(id: 5, name: "佐野 文", avatar: .avatarFlower,
        x: "aya_tanka", followingCount: 41, otherFollowers: 128)
    static let ritsu = User(id: 6, name: "冬野 律", avatar: .avatarMoon,
        bio: "北の町から。", followingCount: 12, otherFollowers: 9)
    static let tamaki = User(id: 7, name: "木下 環", avatar: .avatarLeaf,
        followingCount: 3, otherFollowers: 24)
}

extension Publication {
    init(id: Int, author: User, likes: Int, daysAgo: Int) {
        self.init(id: id, author: author, likesByOthers: likes,
                  publishedAt: .now.addingTimeInterval(-Double(daysAgo) * 86400))
    }
}

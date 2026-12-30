enum WorkType: String, CaseIterable {
    case poem = "短歌", sequence = "連作", collection = "歌集"

    var listLabel: String { rawValue + "一覧" }
    var createLabel: String { rawValue + "を作る" }
    var editLabel: String { rawValue + "を編集" }
}

enum Feed: String, CaseIterable {
    case featured = "おすすめ", recent = "新着", following = "フォロー中"
}

enum ScreenTab: Hashable {
    case feed(Feed)
    case work(WorkType)
    case poet

    var label: String {
        switch self {
        case .feed(let feed): feed.rawValue
        case .work(let type): type.rawValue
        case .poet: "歌人"
        }
    }
}

enum Screen: Hashable {
    case shared(WorkType), personal(WorkType)
    case likes, search, notifications, profile, settings

    var tabs: [ScreenTab] {
        switch self {
        case .shared: Feed.allCases.map(ScreenTab.feed)
        case .likes, .profile: WorkType.allCases.map(ScreenTab.work)
        case .search: WorkType.allCases.map(ScreenTab.work) + [.poet]
        case .personal, .notifications, .settings: []
        }
    }

    var label: String {
        switch self {
        case .shared(let type), .personal(let type): type.rawValue
        case .likes: "いいね"
        case .search: "検索"
        case .notifications: "通知"
        case .profile: "マイページ"
        case .settings: "設定"
        }
    }

    var barTitle: String {
        switch self {
        case .shared(let type), .personal(let type): type.listLabel
        default: label
        }
    }

    var heading: String? {
        switch self {
        case .personal: "創作"
        case .shared: "共有"
        default: nil
        }
    }

    var context: String {
        heading.map { $0 + "　" + label } ?? label
    }
}

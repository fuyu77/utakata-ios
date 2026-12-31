enum WorkType: String, CaseIterable {
    case poem = "短歌", sequence = "連作", collection = "歌集"

    var listTitle: String { rawValue + "一覧" }
    var createTitle: String { rawValue + "作成" }
    var editTitle: String { rawValue + "編集" }
    var selectTitle: String { rawValue + "選択" }
}

enum Feed: String, CaseIterable {
    case featured = "おすすめ", recent = "新着", following = "フォロー中"
}

enum Screen: Hashable {
    case shared(WorkType), personal(WorkType)
    case likes, search, notifications, profile, settings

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
        case .shared(let type), .personal(let type): type.listTitle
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

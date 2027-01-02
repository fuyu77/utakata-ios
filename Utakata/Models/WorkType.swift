enum WorkType: String, CaseIterable {
    case poem = "短歌", sequence = "連作", book = "歌集"
}

enum Feed: String, CaseIterable {
    case featured = "おすすめ", recent = "新着", following = "フォロー中"
}

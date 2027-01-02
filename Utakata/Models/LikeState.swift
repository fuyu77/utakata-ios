struct LikeState: Equatable {
    let isLiked: Bool
    let likesByOthers: Int

    var count: Int { isLiked ? countWhenLiked : likesByOthers }
    var countWhenLiked: Int { likesByOthers + 1 }
}

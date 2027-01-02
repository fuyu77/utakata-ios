struct FollowState {
    let canFollow: Bool
    let isFollowing: Bool
    let followingCount: Int
    let otherFollowers: Int

    var followerCount: Int { isFollowing ? countWhenFollowing : otherFollowers }
    var countWhenFollowing: Int { otherFollowers + 1 }
}

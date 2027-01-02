import Foundation
import Observation

@Observable
final class SharedWorks {
    let poems: Publications<PublishedPoem>
    let sequences: Publications<PublishedSequence>
    let books: Publications<PublishedBook>
    private let viewerID: User.ID
    private var following: Set<User.ID>
    private var likes: [WorkType: Set<Int>] = [:]

    init(poems: Publications<PublishedPoem>, sequences: Publications<PublishedSequence>,
         books: Publications<PublishedBook>, viewerID: User.ID, following: Set<User.ID>) {
        self.poems = poems
        self.sequences = sequences
        self.books = books
        self.viewerID = viewerID
        self.following = following.subtracting([viewerID])
    }

    func works<Work>(_ source: Publications<Work>, in feed: Feed) -> [Work] {
        switch feed {
        case .featured: source.featured
        case .recent: source.recent
        case .following: source.recent.filter { following.contains($0.publication.author.id) }
        }
    }

    func likeState(for publication: Publication, in type: WorkType) -> LikeState {
        LikeState(isLiked: likes[type, default: []].contains(publication.id),
                  likesByOthers: publication.likesByOthers)
    }

    func toggleLike(_ id: Int, in type: WorkType) {
        if !likes[type, default: []].insert(id).inserted {
            likes[type]?.remove(id)
        }
    }

    func followState(for user: User) -> FollowState {
        FollowState(canFollow: canFollow(user.id), isFollowing: following.contains(user.id),
                    followingCount: user.followingCount, otherFollowers: user.otherFollowers)
    }

    private func canFollow(_ id: User.ID) -> Bool { id != viewerID }

    func toggleFollow(_ id: User.ID) {
        guard canFollow(id) else { return }
        if !following.insert(id).inserted { following.remove(id) }
    }
}

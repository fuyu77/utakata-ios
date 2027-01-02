import Foundation
import Observation

struct Publications<Work: PublishedItem> {
    let featured: [Work]
    let recent: [Work]

    init(works: [Work], featuredIDs: [Int] = []) {
        recent = works.sorted { $0.publication.publishedAt > $1.publication.publishedAt }
        let byID = Dictionary(uniqueKeysWithValues: works.map { ($0.publication.id, $0) })
        featured = featuredIDs.compactMap { byID[$0] }
    }

    func by(_ author: User) -> [Work] {
        recent.filter { $0.publication.author.id == author.id }
    }
}

@Observable final class Sharing {
    let poems: Publications<PublishedPoem>
    let sequences: Publications<PublishedWork<SequenceText>>
    let books: Publications<PublishedWork<[PublishedEntry]>>
    let viewerID: User.ID
    private var following: Set<User.ID>
    private var likes: [WorkType: Set<Int>] = [:]

    init(poems: Publications<PublishedPoem>, sequences: Publications<PublishedWork<SequenceText>>,
         books: Publications<PublishedWork<[PublishedEntry]>>, viewerID: User.ID, following: Set<User.ID>) {
        self.poems = poems
        self.sequences = sequences
        self.books = books
        self.viewerID = viewerID
        self.following = following
    }

    func works<Work>(_ source: Publications<Work>, in feed: Feed) -> [Work] {
        switch feed {
        case .featured: source.featured
        case .recent: source.recent
        case .following: source.recent.filter { isFollowing($0.publication.author.id) }
        }
    }

    var likedPoemIDs: Set<Int> { likes[.poem, default: []] }

    func isLiked(_ id: Int, in type: WorkType) -> Bool {
        likes[type, default: []].contains(id)
    }

    func likeCount(for publication: Publication, in type: WorkType) -> Int {
        publication.likeCount(liked: isLiked(publication.id, in: type))
    }

    func toggleLike(_ id: Int, in type: WorkType) {
        if isLiked(id, in: type) {
            likes[type]?.remove(id)
        } else {
            likes[type, default: []].insert(id)
        }
    }

    func isFollowing(_ id: User.ID) -> Bool {
        following.contains(id)
    }

    func toggleFollow(_ id: User.ID) {
        guard id != viewerID else { return }
        if isFollowing(id) {
            following.remove(id)
        } else {
            following.insert(id)
        }
    }
}

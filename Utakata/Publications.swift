import SwiftUI

struct User: Identifiable, Equatable {
    let id: Int
    let name: String
    let avatar: ImageResource
    var bio = ""
    var x: String?
    let followingCount: Int
    let otherFollowers: Int
}

struct Publication: Equatable {
    let id: Int
    let author: User
    let likes: Int
    let publishedAt: Date

    func likeCount(liked: Bool) -> Int { likes + (liked ? 1 : 0) }
}

protocol PublishedItem {
    var publication: Publication { get }
}

struct PublishedPoem: PublishedItem, Identifiable {
    let parts: [Poem.Part]
    var id: Int { publication.id }
    let publication: Publication

    var verse: Verse { Verse(parts: parts, publication: publication) }
}

struct PublishedWork<Content>: PublishedItem, Identifiable {
    var id: Int { publication.id }
    let publication: Publication
    let title: String
    let content: Content
}

struct SequenceText {
    let poems: [[Poem.Part]]
}

enum PublishedEntry {
    case sequence(String, [[Poem.Part]], id: UUID = UUID())
    case prose(Prose)
}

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
    var following: Set<User.ID>
    private var likes: [WorkType: Set<Int>] = [:]

    subscript(likes type: WorkType) -> Set<Int> {
        get { likes[type, default: []] }
        set { likes[type] = newValue }
    }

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
        case .following: source.recent.filter { following.contains($0.publication.author.id) }
        }
    }
}

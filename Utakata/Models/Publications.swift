import Foundation
import DeveloperToolsSupport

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

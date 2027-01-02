import Foundation

protocol PublishedWork: Identifiable where ID == Int {
    var publication: Publication { get }
}

extension PublishedWork {
    var id: Int { publication.id }
}

protocol PublishedTitledWork: PublishedWork {
    var title: String { get }
}

struct PublishedPoem: @MainActor PublishedWork {
    let parts: [Poem.Part]
    let publication: Publication
}

struct PublishedSequence: @MainActor PublishedTitledWork {
    let publication: Publication
    let title: String
    let poems: [[Poem.Part]]
}

struct PublishedBook: @MainActor PublishedTitledWork {
    let publication: Publication
    let title: String
    let entries: [PublishedBookEntry]
}

enum PublishedBookEntry {
    case sequence(String, [[Poem.Part]], id: UUID = UUID())
    case prose(Prose)
}

import Foundation

struct Publications<Work: PublishedWork> {
    let featured: [Work]
    let recent: [Work]

    init(works: [Work], featuredIDs: [Int] = []) {
        recent = works.sorted { $0.publication.publishedAt > $1.publication.publishedAt }
        let byID = Dictionary(uniqueKeysWithValues: works.map { ($0.id, $0) })
        featured = featuredIDs.compactMap { byID[$0] }
    }

    func by(_ author: User) -> [Work] {
        recent.filter { $0.publication.author.id == author.id }
    }
}

import Foundation

struct Publication: Equatable {
    let id: Int
    let author: User
    let likesByOthers: Int
    let publishedAt: Date
}

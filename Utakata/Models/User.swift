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

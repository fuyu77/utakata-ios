import Foundation

protocol TitledWork: Identifiable, Equatable {
    var title: String { get set }
    var createdAt: Date { get set }
}

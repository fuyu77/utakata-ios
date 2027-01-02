import Foundation

protocol TitledWork: Identifiable, Equatable {
    var title: String { get set }
    var createdAt: Date { get set }
}

extension TitledWork {
    var normalized: Self {
        var work = self
        work.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return work
    }

    var canSave: Bool { !normalized.title.isEmpty }
}

import Foundation

enum BookEntry: Identifiable, Equatable {
    case sequence(PoemSequence.ID)
    case prose(Prose)

    fileprivate var proseID: Prose.ID? {
        guard case .prose(let prose) = self else { return nil }
        return prose.id
    }

    var id: UUID {
        switch self {
        case .sequence(let id): id
        case .prose(let prose): prose.id
        }
    }
}

struct Book: @MainActor TitledWork {
    let id = UUID()
    var title: String
    var createdAt: Date = .now
    private(set) var entries: [BookEntry] = []

    func containsSequence(_ id: PoemSequence.ID) -> Bool {
        entries.contains(.sequence(id))
    }

    mutating func addSequence(_ id: PoemSequence.ID) {
        guard !containsSequence(id), !containsProse(id) else { return }
        entries.append(.sequence(id))
    }

    mutating func removeSequence(_ id: PoemSequence.ID) {
        entries.removeAll { $0 == .sequence(id) }
    }

    func containsProse(_ id: Prose.ID) -> Bool {
        entries.contains { $0.proseID == id }
    }

    mutating func saveProse(_ prose: Prose) {
        guard prose.canSave, !containsSequence(prose.id) else { return }
        let prose = prose.normalized
        if let index = entries.firstIndex(where: { $0.proseID == prose.id }) {
            entries[index] = .prose(prose)
        } else {
            entries.append(.prose(prose))
        }
    }

    mutating func deleteProse(_ id: Prose.ID) {
        entries.removeAll { $0.proseID == id }
    }

    mutating func moveEntry(_ id: BookEntry.ID, by distance: Int) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        entries.moveItem(at: index, by: distance)
    }
}

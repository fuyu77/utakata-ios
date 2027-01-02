import Foundation

struct Prose: Identifiable, Equatable {
    let id = UUID()
    var title = ""
    var text = ""

    var excerpt: String {
        String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(32))
            .components(separatedBy: .newlines).first ?? ""
    }

    var label: String { title.isEmpty ? excerpt : title }
}

enum BookEntry: Identifiable, Equatable {
    case sequence(PoemSequence.ID)
    case prose(Prose)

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
        guard !containsSequence(id) else { return }
        entries.append(.sequence(id))
    }

    mutating func removeSequence(_ id: PoemSequence.ID) {
        entries.removeAll { $0 == .sequence(id) }
    }

    func containsProse(_ id: Prose.ID) -> Bool {
        entries.contains { $0.id == id }
    }

    mutating func saveProse(_ prose: Prose) {
        if let index = entries.firstIndex(where: { $0.id == prose.id }) {
            entries[index] = .prose(prose)
        } else {
            entries.append(.prose(prose))
        }
    }

    mutating func deleteProse(_ id: Prose.ID) {
        entries.removeAll { $0.id == id }
    }

    mutating func moveEntry(_ id: BookEntry.ID, by distance: Int) {
        guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
        entries.moveItem(at: index, by: distance)
    }
}

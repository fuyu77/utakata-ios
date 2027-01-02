import Foundation

struct PoemSequence: @MainActor TitledWork {
    let id = UUID()
    var title: String
    var createdAt: Date = .now
    private(set) var poemIDs: [Poem.ID] = []

    func containsPoem(_ id: Poem.ID) -> Bool {
        poemIDs.contains(id)
    }

    mutating func addPoem(_ id: Poem.ID) {
        guard !containsPoem(id) else { return }
        poemIDs.append(id)
    }

    mutating func removePoem(_ id: Poem.ID) {
        poemIDs.removeAll { $0 == id }
    }

    mutating func movePoem(_ id: Poem.ID, by distance: Int) {
        guard let index = poemIDs.firstIndex(of: id) else { return }
        poemIDs.moveItem(at: index, by: distance)
    }
}

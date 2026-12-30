import Foundation
import Observation

protocol TitledWork: Identifiable, Equatable {
    var title: String { get set }
    var createdAt: Date { get set }
}

struct Book: @MainActor TitledWork {
    let id = UUID()
    var title: String
    var createdAt: Date = .now
}

struct PoemSequence: @MainActor TitledWork {
    let id = UUID()
    var title: String
    var createdAt: Date = .now
    var poemIDs: [Poem.ID] = []
}

@Observable
final class PersonalWorks {
    private var poems: [Poem]
    var books: [Book] = []
    var sequences: [PoemSequence] = []

    init(poems: [Poem]) {
        self.poems = poems
    }

    var newestPoemsFirst: [Poem] {
        poems.sorted { $0.createdAt > $1.createdAt }
    }

    var newestSequencesFirst: [PoemSequence] {
        sequences.sorted { $0.createdAt > $1.createdAt }
    }

    func poems(in sequence: PoemSequence) -> [Poem] {
        let byID = Dictionary(uniqueKeysWithValues: poems.map { ($0.id, $0) })
        return sequence.poemIDs.compactMap { byID[$0] }
    }

    @discardableResult
    func create(_ body: [Poem.Part]) -> Poem.ID {
        let poem = Poem(createdAt: .now, body: body)
        poems.append(poem)
        return poem.id
    }

    func update(_ poem: Poem) {
        guard let index = poems.firstIndex(where: { $0.id == poem.id }) else { return }
        poems[index] = poem
    }

    func containsInSequence(_ id: Poem.ID) -> Bool {
        sequences.contains { $0.poemIDs.contains(id) }
    }

    func delete(_ poem: Poem) {
        for index in sequences.indices {
            sequences[index].poemIDs.removeAll { $0 == poem.id }
        }
        poems.removeAll { $0.id == poem.id }
    }
}

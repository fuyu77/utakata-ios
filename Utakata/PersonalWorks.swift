import Foundation
import Observation

protocol TitledWork: Identifiable, Equatable {
    var title: String { get set }
    var createdAt: Date { get set }
}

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
    var entries: [BookEntry] = []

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
    func createPoem(_ body: [Poem.Part]) -> Poem.ID {
        let poem = Poem(createdAt: .now, body: body)
        poems.append(poem)
        return poem.id
    }

    func updatePoem(_ poem: Poem) {
        guard let index = poems.firstIndex(where: { $0.id == poem.id }) else { return }
        poems[index] = poem
    }

    struct Inclusion: Identifiable {
        let sequence: PoemSequence
        let books: [Book]
        var id: PoemSequence.ID { sequence.id }
    }

    func inclusions(of id: Poem.ID) -> [Inclusion] {
        let containing = newestSequencesFirst.filter { $0.poemIDs.contains(id) }
        let newestBooksFirst = books.sorted { $0.createdAt > $1.createdAt }
        return containing.map { sequence in
            Inclusion(sequence: sequence, books: newestBooksFirst.filter {
                $0.entries.contains(.sequence(sequence.id))
            })
        }
    }

    func label(for entry: BookEntry) -> String {
        switch entry {
        case .sequence(let id): sequence(id)?.title ?? ""
        case .prose(let prose): prose.label
        }
    }

    func poem(_ id: Poem.ID) -> Poem? {
        poems.first { $0.id == id }
    }

    func sequence(_ id: PoemSequence.ID) -> PoemSequence? {
        sequences.first { $0.id == id }
    }

    func deleteSequence(_ id: PoemSequence.ID) {
        for index in books.indices {
            books[index].entries.removeAll { $0 == .sequence(id) }
        }
        sequences.removeAll { $0.id == id }
    }

    func deletePoem(_ id: Poem.ID) {
        for index in sequences.indices {
            sequences[index].poemIDs.removeAll { $0 == id }
        }
        poems.removeAll { $0.id == id }
    }
}

import Foundation
import Observation

@Observable
final class PersonalWorks {
    private var poems: [Poem]
    private var books: [Book] = []
    private var sequences: [PoemSequence] = []

    init(poems: [Poem]) {
        self.poems = poems
    }

    var poemsNewestFirst: [Poem] {
        poems.sorted { $0.createdAt > $1.createdAt }
    }

    var sequencesNewestFirst: [PoemSequence] {
        sequences.sorted { $0.createdAt > $1.createdAt }
    }

    var booksNewestFirst: [Book] {
        books.sorted { $0.createdAt > $1.createdAt }
    }

    func poem(_ id: Poem.ID) -> Poem? {
        poems.first { $0.id == id }
    }

    func sequence(_ id: PoemSequence.ID) -> PoemSequence? {
        sequences.first { $0.id == id }
    }

    func book(_ id: Book.ID) -> Book? {
        books.first { $0.id == id }
    }

    func isIncludedInBook(_ id: PoemSequence.ID) -> Bool {
        books.contains { $0.containsSequence(id) }
    }

    func availablePoems(for sequence: PoemSequence) -> [Poem] {
        poemsNewestFirst.filter { !sequence.containsPoem($0.id) }
    }

    func availableSequences(for book: Book) -> [PoemSequence] {
        sequencesNewestFirst.filter { !book.containsSequence($0.id) }
    }

    private var poemsByID: [Poem.ID: Poem] {
        Dictionary(uniqueKeysWithValues: poems.map { ($0.id, $0) })
    }

    func poems(in sequence: PoemSequence) -> [Poem] {
        poems(in: sequence, byID: poemsByID)
    }

    private func poems(in sequence: PoemSequence, byID: [Poem.ID: Poem]) -> [Poem] {
        sequence.poemIDs.compactMap { byID[$0] }
    }

    func contents(of book: Book) -> [ResolvedBookEntry] {
        let byID = poemsByID
        let sequencesByID = Dictionary(uniqueKeysWithValues: sequences.map { ($0.id, $0) })
        return book.entries.compactMap { entry in
            switch entry {
            case .prose(let prose):
                return .prose(prose)
            case .sequence(let id):
                guard let sequence = sequencesByID[id] else { return nil }
                return .sequence(id: id, title: sequence.title, poems: poems(in: sequence, byID: byID))
            }
        }
    }

    @discardableResult
    func createPoem(_ body: [Poem.Part]) -> Poem.ID? {
        guard Poem.canSave(body) else { return nil }
        let poem = Poem(createdAt: .now, body: body)
        poems.append(poem)
        return poem.id
    }

    func updatePoem(_ poem: Poem) {
        guard Poem.canSave(poem.body), let index = poems.firstIndex(where: { $0.id == poem.id }) else { return }
        poems[index] = poem
    }

    private func canSave(_ sequence: PoemSequence) -> Bool {
        let ids = Set(poems.map(\.id))
        return sequence.canSave && sequence.poemIDs.allSatisfy(ids.contains)
    }

    private func canSave(_ book: Book) -> Bool {
        let ids = Set(sequences.map(\.id))
        return book.canSave && book.entries.allSatisfy { entry in
            switch entry {
            case .sequence(let id): ids.contains(id)
            case .prose(let prose): prose.canSave
            }
        }
    }

    @discardableResult
    func createSequence(_ draft: PoemSequence) -> PoemSequence.ID? {
        guard sequence(draft.id) == nil, canSave(draft) else { return nil }
        var sequence = draft.normalized
        sequence.createdAt = .now
        sequences.insert(sequence, at: 0)
        return sequence.id
    }

    func updateSequence(_ sequence: PoemSequence) -> Bool {
        guard canSave(sequence),
              let index = sequences.firstIndex(where: { $0.id == sequence.id }) else { return false }
        sequences[index] = sequence.normalized
        return true
    }

    @discardableResult
    func createBook(_ draft: Book) -> Book.ID? {
        guard book(draft.id) == nil, canSave(draft) else { return nil }
        var book = draft.normalized
        book.createdAt = .now
        books.insert(book, at: 0)
        return book.id
    }

    func updateBook(_ book: Book) -> Bool {
        guard canSave(book), let index = books.firstIndex(where: { $0.id == book.id }) else { return false }
        books[index] = book.normalized
        return true
    }

    struct Inclusion: Identifiable {
        let sequence: PoemSequence
        let books: [Book]
        var id: PoemSequence.ID { sequence.id }
    }

    func inclusions(of id: Poem.ID) -> [Inclusion] {
        let orderedBooks = booksNewestFirst
        return sequencesNewestFirst.filter { $0.containsPoem(id) }.map { sequence in
            Inclusion(sequence: sequence, books: orderedBooks.filter { $0.containsSequence(sequence.id) })
        }
    }

    func deleteSequence(_ id: PoemSequence.ID) {
        for index in books.indices {
            books[index].removeSequence(id)
        }
        sequences.removeAll { $0.id == id }
    }

    func deletePoem(_ id: Poem.ID) {
        for index in sequences.indices {
            sequences[index].removePoem(id)
        }
        poems.removeAll { $0.id == id }
    }

    func deleteBook(_ id: Book.ID) {
        books.removeAll { $0.id == id }
    }
}

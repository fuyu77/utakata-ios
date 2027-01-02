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

    var newestPoemsFirst: [Poem] {
        poems.sorted { $0.createdAt > $1.createdAt }
    }

    var newestSequencesFirst: [PoemSequence] {
        sequences.sorted { $0.createdAt > $1.createdAt }
    }

    var newestBooksFirst: [Book] {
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

    @discardableResult
    func createSequence(_ draft: PoemSequence) -> PoemSequence.ID {
        var sequence = draft
        sequence.createdAt = .now
        sequences.insert(sequence, at: 0)
        return sequence.id
    }

    func updateSequence(_ sequence: PoemSequence) {
        guard let index = sequences.firstIndex(where: { $0.id == sequence.id }) else { return }
        sequences[index] = sequence
    }

    @discardableResult
    func createBook(_ draft: Book) -> Book.ID {
        var book = draft
        book.createdAt = .now
        books.insert(book, at: 0)
        return book.id
    }

    func updateBook(_ book: Book) {
        guard let index = books.firstIndex(where: { $0.id == book.id }) else { return }
        books[index] = book
    }

    struct Inclusion: Identifiable {
        let sequence: PoemSequence
        let books: [Book]
        var id: PoemSequence.ID { sequence.id }
    }

    func inclusions(of id: Poem.ID) -> [Inclusion] {
        let orderedBooks = newestBooksFirst
        return newestSequencesFirst.filter { $0.containsPoem(id) }.map { sequence in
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

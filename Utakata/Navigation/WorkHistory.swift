import Foundation
import Observation

struct PoemLocation {
    let poemID: Poem.ID
    var sequenceID: PoemSequence.ID?
}

@Observable
final class WorkHistory {
    enum Work: Equatable {
        case poem(Poem.ID)
        case sequence(PoemSequence.ID)
        case book(Book.ID)
    }

    struct Visit: Identifiable {
        let id = UUID()
        let work: Work
        let start: PoemLocation?
    }

    private(set) var visits: [Visit] = []

    func open(_ work: Work, at start: PoemLocation? = nil) {
        visits.append(Visit(work: work, start: start))
    }

    func close() {
        _ = visits.popLast()
    }

    func deleteCurrent(from works: PersonalWorks) {
        guard let work = visits.last?.work else { return }
        visits.removeAll { $0.work == work }
        switch work {
        case .poem(let id): works.deletePoem(id)
        case .sequence(let id): works.deleteSequence(id)
        case .book(let id): works.deleteBook(id)
        }
    }
}

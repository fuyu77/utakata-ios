import SwiftUI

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
        case .book(let id): works.books.removeAll { $0.id == id }
        }
    }
}

struct WorkDetails: View {
    @Environment(WorkHistory.self) private var history
    @Environment(PersonalWorks.self) private var works

    var body: some View {
        // 訪問ごとに紙面とスクロール領域を残し、最前面だけ操作できるようにする。
        ZStack {
            ForEach(history.visits) { visit in
                detail(visit)
                    .visible(visit.id == history.visits.last?.id)
            }
        }
    }

    @ViewBuilder private func detail(_ visit: WorkHistory.Visit) -> some View {
        let delete = { history.deleteCurrent(from: works) }
        switch visit.work {
        case .poem(let id):
            if let poem = works.poem(id) {
                PoemDetail(poem: poem, delete: delete)
            }
        case .sequence(let id):
            SequenceDetail(id: id, start: visit.start, delete: delete)
        case .book(let id):
            BookDetail(id: id, start: visit.start, delete: delete)
        }
    }
}

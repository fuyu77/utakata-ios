import SwiftUI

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

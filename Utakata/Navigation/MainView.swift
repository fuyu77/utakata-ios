import SwiftUI

struct MainView: View {
    @Environment(SharedWorks.self) private var sharedWorks
    @Environment(PersonalWorks.self) private var works
    @State private var screen = Screen.shared(.poem)
    @State private var selections: [WorkType: Feed] = [:]
    @State private var showingMenu = false
    @State private var composing = false
    @State private var history = WorkHistory()
    @State private var creating: Creation?
    @State private var minimized = false

    private enum Creation { case sequence, book }

    private var tab: Feed? {
        guard case .shared(let type) = screen else { return nil }
        return selectedFeed(type)
    }

    private var center: MainBar.Center {
        guard case .shared(let type) = screen else { return .title(screen.barTitle) }
        return .tabs(Feed.allCases, selection: selectedFeed(type)) { selections[type] = $0 }
    }

    private func selectedFeed(_ type: WorkType) -> Feed {
        selections[type] ?? .featured
    }

    private var createAction: MainBar.CreateAction? {
        switch screen {
        case .personal(.poem):
            .init(label: "短歌を作る") { composing = true }
        case .personal(.sequence):
            .init(label: "連作を作る") { creating = .sequence }
        case .personal(.book):
            .init(label: "歌集を作る") { creating = .book }
        default:
            nil
        }
    }

    var body: some View {
        ZStack {
            SharedPoems(selection: selectedFeed(.poem)) { reading in
                if screen == .shared(.poem) { minimized = reading }
            }
            .visible(screen == .shared(.poem))

            SharedWorkList(selection: selectedFeed(.sequence), type: .sequence, works: sharedWorks.sequences) { work in
                SharedSequenceDetail(sequence: work, showsAuthor: true)
            }
            .visible(screen == .shared(.sequence))

            SharedWorkList(selection: selectedFeed(.book), type: .book, works: sharedWorks.books) { work in
                SharedBookDetail(book: work, showsAuthor: true)
            }
            .visible(screen == .shared(.book))

            PersonalPoems(composing: $composing) { reading in
                if screen == .personal(.poem) { minimized = reading }
            }
            .visible(screen == .personal(.poem))

            PersonalWorkList(works: works.sequencesNewestFirst, createLabel: "連作を作る",
                             create: { creating = .sequence }, open: { history.open(.sequence($0)) })
                .visible(screen == .personal(.sequence))

            PersonalWorkList(works: works.booksNewestFirst, createLabel: "歌集を作る",
                             create: { creating = .book }, open: { history.open(.book($0)) })
                .visible(screen == .personal(.book))
        }
        .overlay(alignment: .bottom) {
            MainBar(
                center: center,
                compact: $minimized,
                openMenu: {
                    minimized = false
                    showingMenu = true
                },
                createAction: createAction
            )
        }
        .onChange(of: screen) { minimized = false }
        .onChange(of: tab) { minimized = false }
        .tint(.primary)
        .fullScreenCover(isPresented: Binding(
            get: { creating != nil || !history.visits.isEmpty },
            set: { if !$0 { creating = nil } }
        )) {
            switch creating {
            case .sequence:
                SequenceEditor { draft in
                    guard let id = works.createSequence(draft) else { return }
                    history.open(.sequence(id))
                    creating = nil
                }
            case .book:
                BookEditor { draft in
                    guard let id = works.createBook(draft) else { return }
                    history.open(.book(id))
                    creating = nil
                }
            case nil:
                WorkDetails()
            }
        }
        .environment(history)
        .fullScreenCover(isPresented: $showingMenu) {
            MainMenu(screen: $screen)
        }
    }
}

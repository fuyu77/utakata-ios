import SwiftUI

struct MainView: View {
    @State private var sharing = Sharing.sample()
    @State private var works = PersonalWorks(poems: SamplePoems.personal)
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

    private var colorScheme: ColorScheme? {
        if case .personal = screen { return nil }
        return .light
    }

    private var createAction: MainBar.CreateAction? {
        switch screen {
        case .personal(.poem):
            .init(label: "短歌を作る") { composing = true }
        case .personal(.sequence):
            .init(label: "連作を作る") { creating = .sequence }
        case .personal(.collection):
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

            SharedWorkList(selection: selectedFeed(.sequence), type: .sequence, works: sharing.sequences) { work in
                SharedDetail(type: .sequence, publication: work.publication) { reading in
                    Paper(verses: work.content.poems.map { Verse(parts: $0) }, liked: .constant([]),
                          onReading: reading, title: .init(text: work.title, authorName: work.publication.author.name))
                }
            }
            .visible(screen == .shared(.sequence))

            SharedWorkList(selection: selectedFeed(.collection), type: .collection, works: sharing.books) { work in
                SharedBookDetail(book: work)
            }
            .visible(screen == .shared(.collection))

            PersonalPoems(composing: $composing) { reading in
                if screen == .personal(.poem) { minimized = reading }
            }
            .visible(screen == .personal(.poem))

            WorkList(works: works.sequences, createLabel: "連作を作る",
                     create: { creating = .sequence }, open: { history.open(.sequence($0)) })
                .visible(screen == .personal(.sequence))

            WorkList(works: works.books, createLabel: "歌集を作る",
                     create: { creating = .book }, open: { history.open(.book($0)) })
                .visible(screen == .personal(.collection))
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
                    var sequence = draft
                    sequence.createdAt = .now
                    works.sequences.insert(sequence, at: 0)
                    history.open(.sequence(sequence.id))
                    creating = nil
                }
            case .book:
                BookEditor { draft in
                    var book = draft
                    book.createdAt = .now
                    works.books.insert(book, at: 0)
                    history.open(.book(book.id))
                    creating = nil
                }
            case nil:
                WorkDetails()
            }
        }
        .environment(history)
        .environment(works)
        .environment(sharing)
        .preferredColorScheme(colorScheme)
        .fullScreenCover(isPresented: $showingMenu) {
            MainMenu(screen: $screen)
        }
    }
}

private struct SharedPoems: View {
    let selection: Feed
    let onReading: (Bool) -> Void
    @Environment(Sharing.self) private var sharing
    @State private var opened: PublishedPoem?
    @State private var author: User?

    var body: some View {
        @Bindable var sharing = sharing
        FeedPages(selection: selection) { tab in
            let poems = sharing.works(sharing.poems, in: tab)
            if poems.isEmpty {
                Text("まだ短歌がありません").font(Typography.action).foregroundStyle(Ink.secondary)
            } else {
                Paper(verses: poems.map(\.verse), liked: $sharing[likes: .poem], onReading: { reading in
                    if selection == tab { onReading(reading) }
                }, onOpenPoem: { id in
                    opened = poems.first { $0.id == id }
                }, onOpenAuthor: { author = $0 })
            }
        }
        .fullScreenCover(item: $opened) { poem in
            SharedPoemDetail(poem: poem, fromProfile: false)
        }
        .fullScreenCover(item: $author) { Profile(user: $0) }
    }
}

struct FeedPages<Content: View>: View {
    let selection: Feed
    @ViewBuilder let page: (Feed) -> Content
    @State private var visited: [Feed] = [.featured]

    var body: some View {
        ZStack {
            ForEach(visited, id: \.self) { tab in
                page(tab).visible(selection == tab)
            }
        }
        .onChange(of: selection) { _, tab in
            if !visited.contains(tab) { visited.append(tab) }
        }
    }
}

extension View {
    // 開いた紙面を残し、横送り・縦スクロール・拡大の位置を保つ。
    func visible(_ active: Bool) -> some View {
        opacity(active ? 1 : 0)
            .allowsHitTesting(active)
            .accessibilityHidden(!active)
    }
}

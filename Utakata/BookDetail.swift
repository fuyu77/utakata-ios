import SwiftUI

struct BookDetail: View {
    let id: Book.ID
    let start: PoemLocation?
    let delete: () -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(WorkHistory.self) private var history
    @State private var navigation = BookNavigation()
    @State private var editing = false
    @State private var confirmingDeletion = false
    @State private var minimized = false

    private func deletionMessage(_ book: Book) -> String? {
        var messages: [String] = []
        if book.entries.contains(where: { if case .prose = $0 { true } else { false } }) {
            messages.append("文章も削除されます。")
        }
        if book.entries.contains(where: { if case .sequence = $0 { true } else { false } }) {
            messages.append("連作と短歌は削除されません。")
        }
        return messages.isEmpty ? nil : messages.joined(separator: "\n")
    }

    var body: some View {
        if let book = works.books.first(where: { $0.id == id }) {
            let sections = works.sections(for: book)
            let contents: (() -> Void)? = book.entries.isEmpty ? nil : { navigation.openContents() }
            ZStack(alignment: .bottom) {
                let edit = { editing = true }
                Paper(verses: [], liked: .constant([]), onReading: { minimized = $0 },
                      title: .init(text: book.title, edit: edit, isBook: true),
                      start: start, bookHTML: sections.map(\.html).joined(), navigation: navigation,
                      onOpenSequence: { history.open(.sequence($0)) },
                      onOpenItem: { history.open(.poem($0)) })
                WorkDetailBar(type: .collection, compact: $minimized,
                              delete: { confirmingDeletion = true }, edit: edit, contents: contents)
            }
            .accessibilityAction(.escape) { history.close() }
            .confirmationModal("この歌集を削除しますか？",
                               message: deletionMessage(book),
                               isPresented: $confirmingDeletion,
                               confirm: "削除する", role: .destructive, action: delete)
            .bookContents(title: book.title, sections: sections, navigation: navigation)
            .fullScreenCover(isPresented: $editing) {
                BookEditor(original: book) { updated in
                    if let index = works.books.firstIndex(where: { $0.id == id }) {
                        works.books[index] = updated
                    }
                    editing = false
                }
            }
        }
    }
}

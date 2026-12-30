import SwiftUI

struct PersonalBooks: View {
    @Binding var isPresented: Bool
    @Environment(PersonalWorks.self) private var works
    @State private var selected: Book.ID?

    var body: some View {
        WorkList(works: works.books, createLabel: "歌集を作る",
                 isPresented: $isPresented, selected: $selected)
            .fullScreenCover(isPresented: $isPresented, onDismiss: { selected = nil }) {
                if let selected {
                    BookDetail(id: selected) {
                        isPresented = false
                        works.books.removeAll { $0.id == selected }
                    }
                } else {
                    BookEditor { draft in
                        var book = draft
                        book.createdAt = .now
                        works.books.insert(book, at: 0)
                        selected = book.id
                    }
                }
            }
    }
}

private struct BookDetail: View {
    let id: Book.ID
    let delete: () -> Void
    @Environment(PersonalWorks.self) private var works
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmingDeletion = false

    var body: some View {
        if let book = works.books.first(where: { $0.id == id }) {
            ZStack(alignment: .bottom) {
                let edit = { editing = true }
                Paper(verses: [], liked: .constant([]), onReading: { _ in },
                      title: .init(text: book.title, edit: edit, isBook: true))
                WorkDetailBar(type: .collection, delete: { confirmingDeletion = true }, edit: edit)
            }
            .accessibilityAction(.escape) { dismiss() }
            .confirmationModal("この歌集を削除しますか？",
                               isPresented: $confirmingDeletion,
                               confirm: "削除する", role: .destructive, action: delete)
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

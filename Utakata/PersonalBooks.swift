import SwiftUI

struct PersonalBooks: View {
    @Binding var isPresented: Bool
    @Environment(PersonalWorks.self) private var works
    @State private var selected: Book.ID?

    var body: some View {
        WorkList(works: works.books, createLabel: "歌集を作る",
                 isPresented: $isPresented, selected: $selected)
            .fullScreenCover(isPresented: $isPresented, onDismiss: { selected = nil }) { [selected] in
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
                        self.selected = book.id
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
    @State private var navigation = BookNavigation()
    @State private var contentsLocation: BookContents.Location?
    @State private var selectedSequence: PoemSequence?
    @State private var selectedPoem: Poem?
    @State private var editing = false
    @State private var confirmingDeletion = false
    @State private var minimized = false

    private func deletionMessage(_ book: Book) -> String? {
        var messages: [String] = []
        if book.entries.contains(where: { if case .prose = $0 { true } else { false } }) {
            messages.append("歌集内の文章も削除されます。")
        }
        if book.entries.contains(where: { if case .sequence = $0 { true } else { false } }) {
            messages.append("収録された連作と短歌は削除されません。")
        }
        return messages.isEmpty ? nil : messages.joined(separator: "\n")
    }

    private func openContents() {
        navigation.current { id in
            contentsLocation = BookContents.Location(id: id)
        }
    }

    var body: some View {
        if let book = works.books.first(where: { $0.id == id }) {
            let contents: (() -> Void)? = book.entries.isEmpty ? nil : { openContents() }
            ZStack(alignment: .bottom) {
                let edit = { editing = true }
                Paper(verses: [], liked: .constant([]), onReading: { minimized = $0 },
                      title: .init(text: book.title, edit: edit, isBook: true),
                      bookHTML: works.paperHTML(for: book), navigation: navigation,
                      onOpenSequence: { selectedSequence = works.sequence($0) },
                      onOpenItem: { id in selectedPoem = works.poem(id) })
                WorkDetailBar(type: .collection, compact: $minimized,
                              delete: { confirmingDeletion = true }, edit: edit, contents: contents)
            }
            .accessibilityAction(.escape) { dismiss() }
            .confirmationModal("この歌集を削除しますか？",
                               message: deletionMessage(book),
                               isPresented: $confirmingDeletion,
                               confirm: "削除する", role: .destructive, action: delete)
            .fullScreenCover(item: $contentsLocation) { location in
                BookContents(book: book, current: location.id) { id in
                    navigation.go(to: id)
                    contentsLocation = nil
                }
            }
            .fullScreenCover(item: $selectedSequence) { sequence in
                SequenceDetail(id: sequence.id) {
                    selectedSequence = nil
                    works.deleteSequence(sequence.id)
                }
            }
            .fullScreenCover(item: $selectedPoem) { poem in
                PoemDetail(poem: poem, inSequence: true, save: works.update) {
                    selectedPoem = nil
                    works.delete(poem)
                }
            }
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

import SwiftUI

struct BookEditor: View {
    var original: Book?
    let save: (Book) -> Void

    var body: some View {
        WorkEditor(title: "歌集", label: "書名", original: original,
                   empty: Book(title: ""), save: save) { _, _ in
            EmptyView()
        }
    }
}

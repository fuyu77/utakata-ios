import Foundation

extension PersonalWorks {
    func paperHTML(for book: Book) -> String {
        book.entries.map { entry in
            let content: String
            switch entry {
            case .prose(let prose):
                let heading = prose.title.isEmpty ? "" : "<h1>\(escapeHTML(prose.title))</h1>"
                content = heading + "<div class='prose'>\(escapeHTML(prose.text))</div>"
            case .sequence(let id):
                guard let sequence = sequence(id) else { return "" }
                let heading = "<h1><button>\(escapeHTML(sequence.title))</button></h1>"
                content = heading + poems(in: sequence).map { Verse(parts: $0.body, itemID: $0.id).html }.joined()
            }
            return "<section id='\(entry.id)'>\(content)</section>"
        }.joined()
    }
}

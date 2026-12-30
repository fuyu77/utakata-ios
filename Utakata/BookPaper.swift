import Foundation

extension PersonalWorks {
    func paperHTML(for book: Book) -> String {
        book.entries.map { entry in
            let content: String
            switch entry {
            case .sequence(let id):
                guard let sequence = sequence(id) else { return "" }
                let heading = "<h1><button>\(escapeHTML(sequence.title))</button></h1>"
                content = heading + poems(in: sequence).map { Verse(parts: $0.body, itemID: $0.id).html }.joined()
            }
            return "<section id='\(entry.id)'>\(content)</section>"
        }.joined()
    }
}

import WebKit

// 詳細を閉じると紙面と一緒に閲覧位置も破棄する。
final class BookNavigation {
    weak var web: WKWebView?

    func current(_ completion: @escaping (UUID?) -> Void) {
        guard let web else { completion(nil); return }
        web.evaluateJavaScript("currentSection()?.id ?? ''") { value, _ in
            completion((value as? String).flatMap(UUID.init(uuidString:)))
        }
    }

    func go(to id: UUID?) {
        web?.callAsyncJavaScript("goToSection(id)", arguments: ["id": id?.uuidString ?? ""],
                                 in: nil, in: .page)
    }
}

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

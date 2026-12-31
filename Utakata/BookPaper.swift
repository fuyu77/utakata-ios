import Observation
import WebKit

// 詳細を閉じると紙面と一緒に閲覧位置も破棄する。
@Observable
final class BookNavigation {
    @ObservationIgnored weak var web: WKWebView?
    var contentsLocation: BookContents.Location?

    func openContents() {
        current { [weak self] id in
            self?.contentsLocation = BookContents.Location(id: id)
        }
    }

    private func current(_ completion: @escaping (UUID?) -> Void) {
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

struct BookSection: Identifiable {
    enum Content {
        case sequence(title: String, verses: [Verse], canOpen: Bool)
        case prose(Prose)
    }

    let id: UUID
    let content: Content

    var label: String {
        switch content {
        case .sequence(let title, _, _): title
        case .prose(let prose): prose.label
        }
    }

    var html: String {
        let body: String
        switch content {
        case .prose(let prose):
            let heading = prose.title.isEmpty ? "" : "<h1>\(escapeHTML(prose.title))</h1>"
            body = heading + "<div class='prose'>\(escapeHTML(prose.text))</div>"
        case .sequence(let title, let verses, let canOpen):
            let text = escapeHTML(title)
            let heading = canOpen ? "<button>\(text)</button>" : text
            body = "<h1>\(heading)</h1>" + verses.map(\.html).joined()
        }
        return "<section id='\(id)'>\(body)</section>"
    }
}

extension PersonalWorks {
    func sections(for book: Book) -> [BookSection] {
        book.entries.compactMap { entry in
            switch entry {
            case .prose(let prose):
                return BookSection(id: prose.id, content: .prose(prose))
            case .sequence(let id):
                guard let sequence = sequence(id) else { return nil }
                let verses = poems(in: sequence).map { Verse(parts: $0.body, itemID: $0.id) }
                return BookSection(id: id, content: .sequence(title: sequence.title, verses: verses, canOpen: true))
            }
        }
    }
}

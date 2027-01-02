import Foundation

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
            let heading = prose.title.isEmpty ? "" : Paper.Title(text: prose.title).headingHTML()
            body = heading + "<div class='prose'>\(escapeHTML(prose.text))</div>"
        case .sequence(let title, let verses, let canOpen):
            let heading = Paper.Title(text: title).headingHTML(actionDescription: canOpen ? "連作を開く" : nil)
            body = heading + verses.map { $0.html() }.joined()
        }
        return "<section id='\(id)'>\(body)</section>"
    }
}

extension BookSection {
    init(_ entry: ResolvedBookEntry) {
        switch entry {
        case .sequence(let id, let title, let poems):
            let verses = poems.map { Verse(parts: $0.body, itemID: $0.id) }
            self.init(id: id, content: .sequence(title: title, verses: verses, canOpen: true))
        case .prose(let prose):
            self.init(id: prose.id, content: .prose(prose))
        }
    }

    init(_ entry: PublishedBookEntry) {
        switch entry {
        case .sequence(let title, let poems, let id):
            let verses = poems.map { Verse(parts: $0) }
            self.init(id: id, content: .sequence(title: title, verses: verses, canOpen: false))
        case .prose(let prose):
            self.init(id: prose.id, content: .prose(prose))
        }
    }
}

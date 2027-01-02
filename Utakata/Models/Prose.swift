import Foundation

struct Prose: Identifiable, Equatable {
    let id = UUID()
    var title = ""
    var text = ""

    var normalized: Self {
        var prose = self
        prose.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return prose
    }

    var canSave: Bool { !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var excerpt: String {
        String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(32))
            .components(separatedBy: .newlines).first ?? ""
    }

    var label: String { title.isEmpty ? excerpt : title }
}

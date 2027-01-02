import Foundation

struct Poem: Identifiable {
    struct Part: Equatable {
        enum Run: Equatable {
            case text(String)
            case combined(String)
        }

        // 一つのルビを付けた親文字に、通常の文字と複数の縦中横を含められる。
        let runs: [Run]
        let rubyText: String?

        var text: String {
            runs.map { run in
                switch run {
                case .text(let value), .combined(let value): value
                }
            }.joined()
        }

        static func text(_ text: String) -> Self { Self(runs: [.text(text)], rubyText: nil) }
        static func combined(_ text: String) -> Self { Self(runs: [.combined(text)], rubyText: nil) }
        static func ruby(_ text: String, _ rubyText: String) -> Self {
            Self(runs: [.text(text)], rubyText: rubyText)
        }
    }

    struct Draft: Identifiable {
        let id = UUID()
        var body: [Part]
    }

    let id = UUID()
    var createdAt: Date
    private(set) var drafts: [Draft]
    private var currentIndex = 0

    init(createdAt: Date, body: [Part]) {
        self.createdAt = createdAt
        drafts = [Draft(body: body)]
    }

    static func canSave(_ body: [Part]) -> Bool {
        !body.map(\.text).joined().trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var current: Draft { drafts[currentIndex] }
    var body: [Part] {
        get { current.body }
        set { editDraft(current.id, body: newValue) }
    }

    var canAddDraft: Bool { drafts.count < 6 }

    mutating func addDraft(_ body: [Part]) {
        guard canAddDraft, Self.canSave(body) else { return }
        drafts.append(Draft(body: body))
    }

    mutating func editDraft(_ id: Draft.ID, body: [Part]) {
        guard Self.canSave(body), let index = drafts.firstIndex(where: { $0.id == id }) else { return }
        drafts[index].body = body
    }

    mutating func useDraft(_ id: Draft.ID) {
        guard let index = drafts.firstIndex(where: { $0.id == id }) else { return }
        currentIndex = index
    }

    mutating func deleteDraft(_ id: Draft.ID) {
        guard let index = drafts.firstIndex(where: { $0.id == id }), index != currentIndex else { return }
        drafts.remove(at: index)
        if index < currentIndex { currentIndex -= 1 }
    }
}

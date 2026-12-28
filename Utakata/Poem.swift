import Foundation

struct Poem: Identifiable {
    struct Part: Equatable {
        enum Run: Equatable {
            case text(String)
            case combined(String)
        }

        // 一つの読みの親文字に、通常の文字と複数の縦中横を含められる。
        let runs: [Run]
        let reading: String?

        static func text(_ text: String) -> Self { Self(runs: [.text(text)], reading: nil) }
        static func combined(_ text: String) -> Self { Self(runs: [.combined(text)], reading: nil) }
        static func ruby(_ text: String, _ reading: String) -> Self {
            Self(runs: [.text(text)], reading: reading)
        }
    }

    let id = UUID()
    private(set) var drafts: [[Part]]
    private(set) var bodyIndex = 0

    init(body: [Part], alternatives: [[Part]] = []) {
        drafts = [body] + alternatives
        precondition(drafts.count <= Self.draftLimit)
    }

    static let draftLimit = 6
    var body: [Part] { drafts[bodyIndex] }
    var canAddDraft: Bool { drafts.count < Self.draftLimit }

    func draftText(at index: Int) -> String {
        drafts[index].map { part in
            let text = part.runs.map { run in
                switch run {
                case .text(let value), .combined(let value): value
                }
            }.joined()
            return text + (part.reading.map { "（\($0)）" } ?? "")
        }.joined()
    }

    mutating func updateDraft(at index: Int, with parts: [Part]) {
        drafts[index] = parts
    }

    mutating func addDraft(_ parts: [Part]) {
        guard canAddDraft else { return }
        drafts.append(parts)
    }

    mutating func useDraft(at index: Int) {
        bodyIndex = index
    }

    mutating func removeDraft(at index: Int) {
        guard index != bodyIndex else { return }
        drafts.remove(at: index)
        if index < bodyIndex { bodyIndex -= 1 }
    }
}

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

        var text: String {
            runs.map { run in
                switch run {
                case .text(let value), .combined(let value): value
                }
            }.joined()
        }

        static func text(_ text: String) -> Self { Self(runs: [.text(text)], reading: nil) }
        static func combined(_ text: String) -> Self { Self(runs: [.combined(text)], reading: nil) }
        static func ruby(_ text: String, _ reading: String) -> Self {
            Self(runs: [.text(text)], reading: reading)
        }
    }

    let id = UUID()
    var createdAt: Date
    var body: [Part]
}

import SwiftUI

// 同じ読みが隣接しても、別々に付けたルビの境界を保持する。
private final class Notation: NSObject {
    static let key = NSAttributedString.Key("UtakataNotation")
    let reading: String?
    let combined: Bool

    init(reading: String? = nil, combined: Bool = false) {
        self.reading = reading
        self.combined = combined
    }

    var attributes: [NSAttributedString.Key: Any] {
        let style: NSUnderlineStyle = combined ? .single : [.single, .patternDot]
        return [Self.key: self, .underlineStyle: style.rawValue, .underlineColor: UIColor.secondaryLabel]
    }
}

@MainActor @Observable
final class PoemInput: NSObject, UITextViewDelegate {
    let view = UITextView()
    private(set) var parts: [Poem.Part] = []
    private(set) var isBlank = true
    private(set) var target = NSRange()
    private(set) var reading: String?
    private(set) var hasNotation = false
    private(set) var cursor = 0

    private var storage: NSTextStorage { view.textStorage }
    private var fullRange: NSRange { NSRange(location: 0, length: storage.length) }
    private let base: [NSAttributedString.Key: Any] = {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 7
        return [.font: UIFont(name: "HiraMinProN-W3", size: 19) ?? UIFont.systemFont(ofSize: 19),
                .foregroundColor: UIColor.label, .paragraphStyle: paragraph]
    }()

    init(parts: [Poem.Part]) {
        super.init()
        view.backgroundColor = .clear
        view.returnKeyType = .done
        view.accessibilityLabel = "短歌の本文"
        view.textContainerInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 0)
        for part in parts {
            let text: String
            let notation: Notation?
            switch part {
            case .text(let value):
                text = value
                notation = nil
            case .ruby(let value, let reading):
                text = value
                notation = Notation(reading: reading)
            case .combined(let value, let reading):
                text = value
                notation = Notation(reading: reading, combined: true)
            }
            let attributes = base.merging(notation?.attributes ?? [:]) { _, new in new }
            storage.append(NSAttributedString(string: text, attributes: attributes))
        }
        view.selectedRange = NSRange(location: storage.length, length: 0)
        view.delegate = self
        textViewDidChange(view)
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange,
                  replacementText text: String) -> Bool {
        guard text == "\n" else { return true }
        textView.resignFirstResponder()
        return false
    }

    private func parts(from storage: NSAttributedString) -> [Poem.Part] {
        var result: [Poem.Part] = []
        storage.enumerateAttribute(Notation.key, in: fullRange) { value, range, _ in
            let text = (storage.string as NSString).substring(with: range)
            let notation = value as? Notation
            if notation?.combined == true {
                result.append(.combined(text, reading: notation?.reading))
            } else if let reading = notation?.reading {
                result.append(.ruby(text, reading))
            } else {
                result.append(.text(text))
            }
        }
        return result
    }

    func previewRuby(_ value: String, in range: NSRange) -> [Poem.Part] {
        let preview = NSMutableAttributedString(attributedString: storage)
        apply(ruby(value, in: range), in: range, to: preview)
        return parts(from: preview)
    }

    func textViewDidChange(_ textView: UITextView) {
        // 貼り付けや音声入力など、入力経路にかかわらず一首を一行に保つ。
        if storage.string.contains(where: \.isNewline) {
            let text = storage.string
            let breaks = text.indices.filter { text[$0].isNewline }
            for index in breaks.reversed() {
                storage.deleteCharacters(in: NSRange(index...index, in: text))
            }
        }
        isBlank = storage.string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        parts = parts(from: storage)
        textViewDidChangeSelection(view)
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        target = view.selectedRange
        cursor = NSMaxRange(target)
        reading = nil
        hasNotation = false
        guard view.markedTextRange == nil else {
            target = NSRange()
            return
        }

        // 境界で続けて書いた文字には、直前の表記を引き継がない。
        var typing = base
        if storage.length > 0, NSMaxRange(target) <= storage.length {
            var range = NSRange()
            let index = min(target.location, storage.length - 1)
            if let notation = storage.attribute(Notation.key, at: index, longestEffectiveRange: &range,
                                                in: fullRange) as? Notation {
                if target.length == 0 {
                    if target.location > range.location && target.location < NSMaxRange(range) {
                        typing.merge(notation.attributes) { _, new in new }
                    }
                    target = range
                }
                if target == range { reading = notation.reading }
            }
            storage.enumerateAttribute(Notation.key, in: target) { value, _, stop in
                if value != nil {
                    hasNotation = true
                    stop.pointee = true
                }
            }
        }
        if view.selectedRange.length == 0 { view.typingAttributes = typing }
    }

    // 同じ範囲に重ねるときは、もう一方の指定を残す。
    private func ruby(_ value: String, in range: NSRange) -> Notation {
        var run = NSRange()
        let notation = storage.attribute(Notation.key, at: range.location, longestEffectiveRange: &run,
                                         in: fullRange) as? Notation
        return Notation(reading: value, combined: run == range && notation?.combined == true)
    }

    func setRuby(_ value: String, in range: NSRange) { apply(ruby(value, in: range), in: range) }
    func combine() { apply(Notation(reading: reading, combined: true), in: target) }
    func clear() { apply(nil, in: target) }

    private func apply(_ notation: Notation?, in range: NSRange) {
        guard range.length > 0, NSMaxRange(range) <= storage.length else { return }
        apply(notation, in: range, to: storage)
        view.selectedRange = range
        textViewDidChange(view)
    }

    private func apply(_ notation: Notation?, in range: NSRange, to storage: NSMutableAttributedString) {
        // 範囲を選び直した場合は、重なる指定を丸ごと外してから付け直す。
        var affected = range
        storage.enumerateAttribute(Notation.key, in: range) { value, run, _ in
            guard value != nil else { return }
            var full = NSRange()
            _ = storage.attribute(Notation.key, at: run.location, longestEffectiveRange: &full,
                                  in: fullRange)
            affected = NSUnionRange(affected, full)
        }
        storage.beginEditing()
        storage.setAttributes(base, range: affected)
        if let notation { storage.addAttributes(notation.attributes, range: range) }
        storage.endEditing()
    }
}

struct PoemTextView: UIViewRepresentable {
    let input: PoemInput

    func makeUIView(context: Context) -> UITextView { input.view }
    func updateUIView(_ uiView: UITextView, context: Context) {}
}

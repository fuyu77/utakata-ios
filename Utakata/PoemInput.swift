import SwiftUI

private extension NSAttributedString.Key {
    static let ruby = Self("UtakataRuby")
    static let combined = Self("UtakataCombined")
}

// 隣接する同じルビも、別々に付けた場合は別の範囲として扱う。
private final class Ruby: NSObject {
    let rubyText: String
    init(_ rubyText: String) { self.rubyText = rubyText }
}

@MainActor @Observable
final class PoemInput: NSObject, UITextViewDelegate {
    struct PendingNotation {
        enum Kind: String { case ruby = "ルビ", combine = "縦中横" }
        let kind: Kind
        let range: NSRange
    }

    enum Change {
        case ruby(String)
        case combine
        case clear
    }

    // 変換中の文字など、デリゲートの変更判定を通らない入力も本文に反映させない。
    private final class TextView: UITextView {
        var locked = false

        override func insertText(_ text: String) {
            if !locked { super.insertText(text) }
        }

        override func deleteBackward() {
            if !locked { super.deleteBackward() }
        }

        override func setMarkedText(_ markedText: String?, selectedRange: NSRange) {
            if !locked { super.setMarkedText(markedText, selectedRange: selectedRange) }
        }

        override func replace(_ range: UITextRange, withText text: String) {
            if !locked { super.replace(range, withText: text) }
        }
    }

    private let textView = TextView()
    var view: UITextView { textView }
    var pending: PendingNotation? {
        didSet { textView.locked = pending != nil }
    }
    private(set) var parts: [Poem.Part] = []
    private(set) var isBlank = true
    private(set) var target = NSRange()
    private(set) var combineTarget = NSRange()
    private(set) var rubyText: String?
    private(set) var hasNotation = false
    private(set) var cursor = 0

    private var storage: NSTextStorage { view.textStorage }
    private var fullRange: NSRange { NSRange(location: 0, length: storage.length) }
    private let base: [NSAttributedString.Key: Any] = {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 7
        return [.font: Typography.manuscript,
                .foregroundColor: UIColor.label, .paragraphStyle: paragraph]
    }()

    init(parts: [Poem.Part]) {
        super.init()
        view.backgroundColor = .clear
        view.adjustsFontForContentSizeCategory = true
        view.returnKeyType = .done
        view.keyboardDismissMode = .interactive
        view.accessibilityLabel = "短歌の本文"
        view.textContainerInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 0)
        for part in parts {
            let start = storage.length
            for run in part.runs {
                switch run {
                case .text(let text):
                    storage.append(NSAttributedString(string: text, attributes: base))
                case .combined(let text):
                    var attributes = base
                    attributes[.combined] = NSObject()
                    storage.append(NSAttributedString(string: text, attributes: attributes))
                }
            }
            if let rubyText = part.rubyText {
                storage.addAttribute(.ruby, value: Ruby(rubyText),
                                     range: NSRange(location: start, length: storage.length - start))
            }
        }
        updateUnderlines()
        view.selectedRange = NSRange(location: storage.length, length: 0)
        view.delegate = self
        textViewDidChange(view)
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange,
                  replacementText text: String) -> Bool {
        guard pending == nil else { return false }
        guard text == "\n" else { return true }
        textView.resignFirstResponder()
        return false
    }

    private func parts(from storage: NSAttributedString) -> [Poem.Part] {
        var result: [Poem.Part] = []
        storage.enumerateAttribute(.ruby, in: fullRange) { ruby, range, _ in
            var runs: [Poem.Part.Run] = []
            storage.enumerateAttribute(.combined, in: range) { combined, run, _ in
                let text = (storage.string as NSString).substring(with: run)
                runs.append(combined == nil ? .text(text) : .combined(text))
            }
            result.append(Poem.Part(runs: runs, rubyText: (ruby as? Ruby)?.rubyText))
        }
        return result
    }

    func preview(_ change: Change, in range: NSRange) -> [Poem.Part] {
        let preview = NSMutableAttributedString(attributedString: storage)
        apply(change, in: range, to: preview)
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
        textView.invalidateIntrinsicContentSize()
        textViewDidChangeSelection(view)
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        let selection = view.selectedRange
        cursor = NSMaxRange(selection)
        target = NSRange()
        combineTarget = NSRange()
        rubyText = nil
        hasNotation = false
        guard view.markedTextRange == nil else { return }
        guard storage.length > 0, NSMaxRange(selection) <= storage.length else {
            view.typingAttributes = base
            return
        }

        // 一文字の縦中横にはカーソルを置ける内側がない。直後でも再編集できるよう、
        // 右側に表記がなければ左側を見る。表記が隣接するときは右側を優先する。
        var index = selection.location
        if selection.length == 0, index > 0 {
            if index == storage.length {
                index -= 1
            } else {
                let attributes = storage.attributes(at: index, effectiveRange: nil)
                if attributes[.ruby] == nil && attributes[.combined] == nil { index -= 1 }
            }
        }
        var typing = base
        func notation(_ key: NSAttributedString.Key) -> NSRange? {
            var run = NSRange()
            guard let value = storage.attribute(key, at: index, longestEffectiveRange: &run, in: fullRange)
            else { return nil }
            // 境界ではなく内側に入力したときだけ、その表記を引き継ぐ。
            if selection.location > run.location && selection.location < NSMaxRange(run) {
                typing[key] = value
            }
            return run
        }

        let ruby = notation(.ruby)
        let combined = notation(.combined)
        if selection.length == 0 {
            // ルビは親文字全体、縦中横はその中の一組を再編集する。
            target = ruby ?? combined ?? selection
            combineTarget = combined ?? target
            hasNotation = target.length > 0
            if let combined {
                // 先頭でも直前の文字ではなく縦中横の枠を見せる。
                cursor = NSMaxRange(combined)
            }
            view.typingAttributes = typing.merging(underline(for: typing)) { _, new in new }
        } else {
            target = selection
            combineTarget = selection
            storage.enumerateAttributes(in: selection) { attributes, _, stop in
                if attributes[.ruby] != nil || attributes[.combined] != nil {
                    hasNotation = true
                    stop.pointee = true
                }
            }
        }
        if ruby == rubyTarget {
            rubyText = (storage.attribute(.ruby, at: index, effectiveRange: nil) as? Ruby)?.rubyText
        }
    }

    // 縦中横の途中を選択した場合も、親文字の境界で横組みを分割しない。
    var rubyTarget: NSRange { expanded(target, for: .combined) }

    private func expanded(_ range: NSRange, for key: NSAttributedString.Key) -> NSRange {
        var result = range
        storage.enumerateAttribute(key, in: range) { value, run, _ in
            guard value != nil else { return }
            var full = NSRange()
            _ = storage.attribute(key, at: run.location, longestEffectiveRange: &full, in: fullRange)
            result = NSUnionRange(result, full)
        }
        return result
    }

    func apply(_ change: Change, in range: NSRange) {
        guard range.length > 0, NSMaxRange(range) <= storage.length else { return }
        storage.beginEditing()
        apply(change, in: range, to: storage)
        updateUnderlines()
        storage.endEditing()
        switch change {
        case .ruby, .combine:
            view.selectedRange = NSRange(location: storage.length, length: 0)
            view.scrollRangeToVisible(view.selectedRange)
        case .clear:
            view.selectedRange = range
        }
        textViewDidChange(view)
    }

    private func apply(_ change: Change, in range: NSRange, to text: NSMutableAttributedString) {
        switch change {
        case .ruby(let rubyText):
            text.removeAttribute(.ruby, range: expanded(range, for: .ruby))
            text.addAttribute(.ruby, value: Ruby(rubyText), range: range)
        case .combine:
            // 親文字に収まる縦中横なら、既存のルビをそのまま残す。
            var run = NSRange()
            _ = storage.attribute(.ruby, at: range.location, longestEffectiveRange: &run, in: fullRange)
            if NSMaxRange(range) > NSMaxRange(run) {
                text.removeAttribute(.ruby, range: expanded(range, for: .ruby))
            }
            text.removeAttribute(.combined, range: expanded(range, for: .combined))
            text.addAttribute(.combined, value: NSObject(), range: range)
        case .clear:
            text.removeAttribute(.ruby, range: expanded(range, for: .ruby))
            text.removeAttribute(.combined, range: expanded(range, for: .combined))
        }
    }

    private func underline(for attributes: [NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any] {
        guard attributes[.ruby] != nil || attributes[.combined] != nil else { return [:] }
        let style: NSUnderlineStyle = attributes[.combined] == nil ? [.single, .patternDot] : .single
        return [.underlineStyle: style.rawValue, .underlineColor: UIColor.secondaryLabel]
    }

    private func updateUnderlines() {
        storage.removeAttribute(.underlineStyle, range: fullRange)
        storage.removeAttribute(.underlineColor, range: fullRange)
        storage.enumerateAttributes(in: fullRange) { attributes, run, _ in
            storage.addAttributes(underline(for: attributes), range: run)
        }
    }
}

struct PoemTextView: UIViewRepresentable {
    let input: PoemInput

    func makeUIView(context: Context) -> UITextView { input.view }
    func updateUIView(_ uiView: UITextView, context: Context) {}

    // 本文とその下の余白を分け、長い歌は入力欄の中でスクロールする。
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        guard let width = proposal.width else { return nil }
        let textHeight = uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height
        let height = max(ControlLayout.target, ceil(textHeight))
        return CGSize(width: width, height: min(height, proposal.height ?? height))
    }
}

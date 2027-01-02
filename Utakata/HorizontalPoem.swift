import SwiftUI

struct HorizontalPoem: UIViewRepresentable {
    let parts: [Poem.Part]
    @ScaledMetric(relativeTo: .body) private var size = Typography.textSize

    private var text: NSAttributedString {
        let result = NSMutableAttributedString()
        let style = NSMutableParagraphStyle()
        style.lineSpacing = size * 0.8
        for part in parts {
            var attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: Typography.mincho, size: size) ?? .systemFont(ofSize: size),
                .paragraphStyle: style,
                .foregroundColor: UIColor.label
            ]
            if let rubyText = part.rubyText {
                attributes[.init(kCTRubyAnnotationAttributeName as String)] =
                    CTRubyAnnotationCreateWithAttributes(.auto, .auto, .before, rubyText as CFString, [:] as CFDictionary)
            }
            result.append(NSAttributedString(string: part.text, attributes: attributes))
        }
        return result
    }

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 0
        return label
    }

    func updateUIView(_ label: UILabel, context: Context) {
        label.attributedText = text
        label.accessibilityLabel = parts.reading
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UILabel, context: Context) -> CGSize? {
        guard let width = proposal.width else { return nil }
        return uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    }
}

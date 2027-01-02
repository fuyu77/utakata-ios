import SwiftUI

enum Typography {
    static let mincho = "HiraMinProN-W3"
    static let textSize: CGFloat = 18
    static let bookTitleSize: CGFloat = 32
    static let sequenceTitleSize: CGFloat = 23
    static var manuscript: UIFont {
        let font = UIFont(name: mincho, size: textSize) ?? .systemFont(ofSize: textSize)
        return UIFontMetrics(forTextStyle: .body).scaledFont(for: font)
    }
    static let question = Font.custom(mincho, size: 18)
    static let action = Font.custom(mincho, size: 16)
    static let secondaryAction = Font.custom("HiraMinProN-W6", size: 15)
    static let actionSpacing: CGFloat = 1
    static let tab = Font.custom("HiraMinProN-W6", size: 15)
    static let note = Font.custom(mincho, size: 14)
}

enum Ink {
    static let primary = Color(uiColor: .label)
    static let secondary = Color(uiColor: UIColor { traits in
        UIColor(white: traits.userInterfaceStyle == .dark ? 0.7 : 0.37, alpha: 1)
    })
    static let liked = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1, green: 0.58, blue: 0.67, alpha: 1)
            : UIColor(red: 0.69, green: 0.22, blue: 0.33, alpha: 1)
    })
    static let warning = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1, green: 0.56, blue: 0.52, alpha: 1)
            : UIColor(red: 0.69, green: 0.17, blue: 0.15, alpha: 1)
    })
}

enum ControlLayout {
    static let target: CGFloat = 44
    static let barHeight: CGFloat = 48
    static let barMargin: CGFloat = 12
    static let barInset: CGFloat = 8
    static let barActionSpacing: CGFloat = 12
    static let compactBarInset = (barHeight - target) / 2
    static let pressedOpacity = 0.45
    static let disabledOpacity = 0.3
}

struct BarTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(Typography.action)
            .tracking(2)
            .accessibilityAddTraits(.isHeader)
            .lineLimit(1)
            .allowsHitTesting(false)
    }
}

extension View {
    func barSurface() -> some View {
        glassEffect(.regular, in: Capsule())
    }

    func actionBar(title: String? = nil) -> some View {
        self
            .font(Typography.action)
            .buttonStyle(ActionStyle())
            .padding(.horizontal, ControlLayout.barInset)
            .frame(height: ControlLayout.barHeight)
            .overlay {
                if let title { BarTitle(title: title) }
            }
            .barSurface()
            .padding(.horizontal, ControlLayout.barMargin)
    }

    func secondaryActionLabel() -> some View {
        modifier(SecondaryActionLabel())
    }

    func controlFeedback(pressed: Bool, enabled: Bool) -> some View {
        opacity(enabled ? (pressed ? ControlLayout.pressedOpacity : 1) : ControlLayout.disabledOpacity)
    }
}

private struct SecondaryActionLabel: ViewModifier {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityShowButtonShapes) private var showButtonShapes

    func body(content: Content) -> some View {
        content
            .font(Typography.secondaryAction)
            .overlay(alignment: .bottom) {
                let prominent = differentiateWithoutColor || showButtonShapes
                Rectangle()
                    .fill(Ink.primary.opacity(prominent ? 0.75 : 0.25))
                    .frame(height: prominent ? 1 : 0.5)
                    .offset(y: 2)
            }
    }
}

struct ActionStyle: ButtonStyle {
    enum Appearance { case plain, secondary, emphasized, choice }
    private let appearance: Appearance
    @Environment(\.isEnabled) private var enabled

    init(_ appearance: Appearance = .plain) {
        self.appearance = appearance
    }

    func makeBody(configuration: Configuration) -> some View {
        let label = configuration.label
            .tracking(Typography.actionSpacing)

        Group {
            switch appearance {
            case .plain:
                label
            case .secondary:
                label.lineLimit(1).secondaryActionLabel()
            case .emphasized:
                label
                    .padding(.horizontal, 12)
                    .frame(minHeight: 34)
                    .fixedSize()
                    .background { GlassCapsule(role: .action) }
            case .choice:
                label
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
            }
        }
        .font(Typography.action)
        .foregroundStyle(configuration.role == .destructive ? Ink.warning : Ink.primary)
        .frame(minWidth: ControlLayout.target, minHeight: ControlLayout.target)
        .contentShape(Rectangle())
        .controlFeedback(pressed: configuration.isPressed, enabled: enabled)
    }
}

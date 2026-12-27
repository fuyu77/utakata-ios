import SwiftUI

struct BottomBar: View {
    static let height: CGFloat = 48
    let center: Center
    let compact: Bool
    let openMenu: () -> Void
    let pencil: Pencil?

    enum Center {
        case title(String)
        case tabs([ScreenTab], selection: ScreenTab, select: (ScreenTab) -> Void)

        var backgroundOpacity: Double {
            switch self {
            case .tabs: 0.7
            case .title: 0
            }
        }
    }

    struct Pencil {
        let label: String
        let action: () -> Void
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var barAnimation: Animation? {
        reduceMotion ? nil : .timingCurve(0.35, 0, 0.28, 1, duration: 0.30)
    }

    private var barContent: some View {
        HStack {
            Button(action: openMenu) { BarIcon.menu }
                .accessibilityLabel("メニュー")
            Spacer()
            if let pencil {
                Button(action: pencil.action) { BarIcon.pencil }
                    .accessibilityLabel(pencil.label)
                    .opacity(compact ? 0 : 1)
                    .allowsHitTesting(!compact)
                    .accessibilityHidden(compact)
            }
        }
        .padding(.horizontal, 2)
        .frame(height: Self.height)
        .overlay {
            Group {
                switch center {
                case let .tabs(tabs, selection, select):
                    BarTabs(tabs: tabs, selection: selection, select: select)
                        .padding(.horizontal, 48)
                case .title(let title):
                    Text(title)
                        .font(.custom("HiraMinProN-W3", size: 16))
                        .tracking(2).lineLimit(1).padding(.horizontal, 60)
                }
            }
            .opacity(compact ? 0 : 1)
            .allowsHitTesting(!compact)
            .accessibilityHidden(compact)
        }
    }

    var body: some View {
        GeometryReader { bounds in
            // 中身の配置を固定し、ガラスと同じ輪郭で左のメニューまで閉じる。
            barContent
                .frame(width: bounds.size.width)
                .background(.white.opacity(center.backgroundOpacity))
                .frame(width: compact ? Self.height : bounds.size.width, alignment: .leading)
                .clipShape(Capsule())
                .contentShape(Capsule())
                .glassEffect(.regular, in: Capsule())
                .animation(barAnimation, value: compact)
        }
        .frame(height: Self.height)
        .padding(.horizontal, 12)
    }
}

enum BarIcon: View {
    case menu, close, pencil

    var body: some View {
        // 24 × 24 の原図を 22pt で表示。線の多い鉛筆は少し細くする。
        Path { path in
            switch self {
            case .menu:
                for y: CGFloat in [8.75, 15.25] {
                    path.move(to: CGPoint(x: 2.5, y: y))
                    path.addLine(to: CGPoint(x: 21.5, y: y))
                }
            case .close:
                path.move(to: CGPoint(x: 5, y: 5))
                path.addLine(to: CGPoint(x: 19, y: 19))
                path.move(to: CGPoint(x: 5, y: 19))
                path.addLine(to: CGPoint(x: 19, y: 5))
            case .pencil:
                let left = CGPoint(x: 5.1, y: 16.1)
                let right = CGPoint(x: 7.9, y: 18.9)
                path.move(to: CGPoint(x: 3.5, y: 20.5))
                path.addLine(to: left)
                path.addLine(to: CGPoint(x: 18.1, y: 3.1))
                path.addLine(to: CGPoint(x: 20.9, y: 5.9))
                path.addLine(to: right)
                path.closeSubpath()
                path.move(to: left)
                path.addLine(to: right)
            }
        }
        .stroke(style: StrokeStyle(lineWidth: self == .menu ? 1.3 : 1.05, lineJoin: .round))
        .frame(width: 24, height: 24)
        .scaleEffect(22.0 / 24)
        .frame(width: 44, height: 44)
        .contentShape(Rectangle())
    }
}

extension View {
    func editingBar() -> some View {
        self
            .font(.custom("HiraMinProN-W3", size: 16))
            .buttonStyle(EditorButtonStyle())
            .padding(.horizontal, 2)
            .frame(height: BottomBar.height)
            .glassEffect(.regular, in: Capsule())
            .padding(.horizontal, 12)
    }
}

private struct EditorButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(enabled ? (configuration.isPressed ? 0.45 : 1) : 0.3)
    }
}

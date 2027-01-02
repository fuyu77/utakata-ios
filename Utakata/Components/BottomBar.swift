import SwiftUI

struct MainBar: View {
    let center: Center
    let compact: Binding<Bool>
    let openMenu: () -> Void
    let createAction: CreateAction?

    enum Center {
        case title(String)
        case tabs([Feed], selection: Feed, select: (Feed) -> Void)
    }

    struct CreateAction {
        let label: String
        let action: () -> Void
    }

    var body: some View {
        CollapsibleBar(compact: compact) {
            Button(action: openMenu) { BarIcon.menu }
                .accessibilityLabel("メニュー")
        } center: {
            switch center {
            case let .tabs(tabs, selection, select):
                BarTabs(tabs: tabs, selection: selection, label: { $0.rawValue }, select: select)
            case .title(let title):
                BarTitle(title: title)
            }
        } trailing: {
            if let createAction {
                Button(action: createAction.action) { BarIcon.plus }
                    .accessibilityLabel(createAction.label)
            }
        }
    }
}

struct WorkDetailBar: View {
    let type: WorkType
    var compact: Binding<Bool> = .constant(false)
    let delete: () -> Void
    let edit: () -> Void
    var contents: (() -> Void)?
    @Environment(WorkHistory.self) private var history

    var body: some View {
        CollapsibleBar(compact: compact) {
            Button { history.close() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
        } center: {
            if let contents {
                Button("目次", action: contents).buttonStyle(ActionStyle(.secondary))
            } else {
                BarTitle(title: type.rawValue)
            }
        } trailing: {
            HStack(spacing: ControlLayout.barActionSpacing) {
                Button(action: delete) { BarIcon.trash }
                    .accessibilityLabel("この\(type.rawValue)を削除")
                Button(action: edit) { BarIcon.pencil }
                    .accessibilityLabel("\(type.rawValue)を編集")
            }
        }
    }
}

struct CollapsibleBar<Leading: View, Center: View, Trailing: View>: View {
    @Binding var compact: Bool
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let center: () -> Center
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    @State private var leadingWidth: CGFloat = 0
    @State private var trailingWidth: CGFloat = 0

    private var isCompact: Bool { compact && !voiceOver }

    private var barAnimation: Animation? {
        reduceMotion ? nil : .timingCurve(0.35, 0, 0.28, 1, duration: 0.30)
    }

    private func expandedOnly<Content: View>(_ content: Content) -> some View {
        content
            .opacity(isCompact ? 0 : 1)
            .allowsHitTesting(!isCompact)
            .accessibilityHidden(isCompact)
    }

    private var barContent: some View {
        HStack(spacing: 0) {
            HStack(spacing: ControlLayout.barActionSpacing) {
                leading()
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { leadingWidth = $0 }
            Spacer()
            expandedOnly(trailing())
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { trailingWidth = $0 }
        }
        .font(Typography.action)
        .buttonStyle(ActionStyle())
        .padding(.horizontal, isCompact ? ControlLayout.compactBarInset : ControlLayout.barInset)
        .frame(height: ControlLayout.barHeight)
        .overlay {
            expandedOnly(center())
                .padding(.horizontal, ControlLayout.barInset + max(ControlLayout.barHeight, leadingWidth, trailingWidth))
        }
    }

    var body: some View {
        GeometryReader { bounds in
            // 中身の配置を保ち、ガラスと同じ輪郭で左の操作まで閉じる。
            barContent
                .frame(width: bounds.size.width)
                .frame(width: isCompact ? ControlLayout.barHeight : bounds.size.width, alignment: .leading)
                .clipShape(Capsule())
                .contentShape(Capsule())
                .barSurface()
                .animation(barAnimation, value: isCompact)
        }
        .frame(height: ControlLayout.barHeight)
        .padding(.horizontal, ControlLayout.barMargin)
        .onChange(of: voiceOver) { compact = false }
    }
}

enum BarIcon: View {
    case menu, close, plus, pencil, trash

    var body: some View {
        // 24 × 24 の原図を 22pt で表示。一覧の左右に並ぶメニューと＋は幅と線の太さを揃える。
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
            case .plus:
                path.move(to: CGPoint(x: 2.5, y: 12))
                path.addLine(to: CGPoint(x: 21.5, y: 12))
                path.move(to: CGPoint(x: 12, y: 2.5))
                path.addLine(to: CGPoint(x: 12, y: 21.5))
            case .trash:
                path.move(to: CGPoint(x: 3, y: 6))
                path.addLine(to: CGPoint(x: 21, y: 6))
                path.move(to: CGPoint(x: 9, y: 6))
                path.addLine(to: CGPoint(x: 9, y: 3))
                path.addLine(to: CGPoint(x: 15, y: 3))
                path.addLine(to: CGPoint(x: 15, y: 6))
                path.move(to: CGPoint(x: 5, y: 6))
                path.addLine(to: CGPoint(x: 6, y: 21))
                path.addLine(to: CGPoint(x: 18, y: 21))
                path.addLine(to: CGPoint(x: 19, y: 6))
                for x: CGFloat in [10, 14] {
                    path.move(to: CGPoint(x: x, y: 9))
                    path.addLine(to: CGPoint(x: x, y: 18))
                }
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
        .stroke(style: StrokeStyle(lineWidth: self == .menu || self == .plus ? 1.3 : 1.05, lineJoin: .round))
        .frame(width: 24, height: 24)
        .scaleEffect(22.0 / 24)
    }
}

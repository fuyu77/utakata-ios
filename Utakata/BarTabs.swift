import SwiftUI

struct BarTabs<Tab: Hashable>: View {
    let tabs: [Tab]
    let selection: Tab
    let label: (Tab) -> String
    let select: (Tab) -> Void
    @State private var labelWidths: [Tab: CGFloat] = [:]
    @State private var tabWidth: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private func labelOffset(for tab: Tab) -> CGFloat {
        guard tabs.count == 3, tab != tabs[1],
              let left = labelWidths[tabs[0]], let middle = labelWidths[tabs[1]],
              let right = labelWidths[tabs[2]] else { return 0 }

        // 中央を固定し、両端に半間隔ずつ、文字間に一間隔ずつ配る。
        let leftGap = tabWidth - (left + middle) / 2
        let rightGap = tabWidth - (middle + right) / 2
        let idealGap = tabWidth - (left + middle + right) / 3
        // 左右の文字は内側にだけ動かし、隣のガラスとの間に4pt残す。
        let gap = min(idealGap, leftGap, rightGap)
        let isLeft = tab == tabs.first
        let limit = max(0, (tabWidth - max(isLeft ? left : right, middle)) / 2 - 4)
        let shift = min((isLeft ? leftGap : rightGap) - gap, limit)
        return isLeft ? shift : -shift
    }

    var body: some View {
        // 拡大時はラベルを省略せず、選択中の項目から全候補を開く。
        if typeSize >= .xxxLarge {
            Menu {
                Picker("表示する作品", selection: Binding(get: { selection }, set: { select($0) })) {
                    ForEach(tabs, id: \.self) { tab in
                        Text(label(tab)).tag(tab)
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(label(selection))
                        .font(Typography.tab)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: ControlLayout.target)
                .contentShape(Rectangle())
            }
            .foregroundStyle(Ink.primary)
            .accessibilityHint("表示する作品を切り替えます")
        } else {
            tabsRow
        }
    }

    private var tabsRow: some View {
        let slide = Animation.timingCurve(0.35, 0, 0.28, 1, duration: 0.22)
        return HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { tab in
                let selected = selection == tab
                Button {
                    select(tab)
                } label: {
                    Text(label(tab))
                        .font(Typography.tab)
                        .tracking(typeSize > .large ? 0 : 1.2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(selected ? Ink.primary : Ink.secondary)
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                            labelWidths[tab] = width
                        }
                        .frame(minWidth: ControlLayout.target, minHeight: ControlLayout.target)
                        .anchorPreference(key: SelectedTabBounds.self, value: .bounds) {
                            selected ? $0 : nil
                        }
                        .offset(x: labelOffset(for: tab))
                        .frame(minWidth: ControlLayout.target, maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TabPressStyle())
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .frame(maxWidth: 288)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            tabWidth = width / CGFloat(tabs.count)
        }
        .backgroundPreferenceValue(SelectedTabBounds.self) { anchor in
            if let anchor {
                GeometryReader { proxy in
                    let bounds = proxy[anchor]
                    let glassWidth = proxy.size.width / CGFloat(tabs.count)
                    GlassCapsule(role: .selection)
                        .frame(width: glassWidth, height: 31)
                        .position(x: bounds.midX, y: bounds.midY)
                        .animation(reduceMotion ? nil : slide, value: selection)
                }
                .allowsHitTesting(false)
            }
        }
    }
}

private struct SelectedTabBounds: PreferenceKey {
    static var defaultValue: Anchor<CGRect>? { nil }

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = nextValue() ?? value
    }
}

private struct TabPressStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.controlFeedback(pressed: configuration.isPressed, enabled: enabled)
    }
}

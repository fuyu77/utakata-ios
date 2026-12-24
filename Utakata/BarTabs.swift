import SwiftUI

struct BarTabs: View {
    let tabs: [ScreenTab]
    let selection: ScreenTab
    let select: (ScreenTab) -> Void
    @State private var labelWidths: [ScreenTab: CGFloat] = [:]
    @State private var tabWidth: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private func labelOffset(for tab: ScreenTab) -> CGFloat {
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
        let slide = Animation.timingCurve(0.35, 0, 0.28, 1, duration: 0.22)
        return HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { tab in
                let selected = selection == tab
                Button {
                    select(tab)
                } label: {
                    Text(tab.label)
                        .font(.custom("HiraMinProN-W3", size: 15))
                        .tracking(1.2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(selected ? Color.primary : Color(white: 0.37))
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                            labelWidths[tab] = width
                        }
                        .frame(minWidth: 44, minHeight: 44)
                        .anchorPreference(key: SelectedTabBounds.self, value: .bounds) {
                            selected ? $0 : nil
                        }
                        .offset(x: labelOffset(for: tab))
                        .frame(minWidth: 44, maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
                    TabLens()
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

private struct TabLens: View {
    var body: some View {
        // 左上からの光を想定し、外周と面取り部分で明暗を反転する。
        let edge = Color(red: 0.09, green: 0.23, blue: 0.25)
        let rim = [0.46, 0.31, 0.21, 0.255, 0.35].map { edge.opacity($0) }
        return ZStack {
            Capsule().strokeBorder(
                .linearGradient(colors: rim, startPoint: .leading, endPoint: .trailing),
                lineWidth: 0.5
            )
            Capsule().inset(by: 0.5).strokeBorder(
                .linearGradient(colors: [.white, .clear, edge.opacity(0.14)],
                                startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 0.8
            )
        }
        .mask {
            LinearGradient(colors: [.black, .black.opacity(0.48), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

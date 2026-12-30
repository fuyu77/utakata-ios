import SwiftUI

struct MainMenu: View {
    @Binding var screen: Screen
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric private var headingSize: CGFloat = 14
    @ScaledMetric private var itemSize: CGFloat = 20

    private var headingWidth: CGFloat { headingSize * 2.4 }
    private let gutter: CGFloat = 24
    private var tracking: CGFloat { itemSize * 0.12 }

    var body: some View {
        GeometryReader { bounds in
            // 二字の項目を中央に揃え、長い項目の右への張り出しを字間二つ分だけ補う。
            let itemLeading = bounds.size.width / 2 - (itemSize + tracking) - 2 * tracking
            let inset = max(16, itemLeading - headingWidth - gutter)
            let items = VStack(alignment: .leading, spacing: 0) {
                entries(WorkType.allCases.map(Screen.personal))
                entries(WorkType.allCases.map(Screen.shared))
                    .padding(.top, 32)
                entries([.likes, .search, .notifications, .profile, .settings])
                    .padding(.top, 48)
            }
            .padding(.leading, inset)
            .padding(.trailing, 16)
            .padding(.vertical, 24)
            ViewThatFits(in: .vertical) {
                items
                ScrollView { items }
            }
            .frame(maxHeight: .infinity)
        }
        .safeAreaInset(edge: .bottom, alignment: .leading, spacing: 0) {
            Button { dismiss() } label: { BarIcon.close }
                .accessibilityLabel("閉じる")
                .padding(.horizontal, ControlLayout.barMargin + ControlLayout.barInset)
                .frame(maxWidth: .infinity, minHeight: ControlLayout.barHeight, alignment: .leading)
                .background(.white)
        }
        .foregroundStyle(Ink.primary)
        .buttonStyle(ActionStyle())
        .preferredColorScheme(.light)
        .accessibilityAction(.escape) { dismiss() }
    }

    private func entries(_ items: [Screen]) -> some View {
        VStack(spacing: 0) {
            ForEach(items, id: \.self) { item in
                HStack(spacing: 0) {
                    Group {
                        if let heading = item.heading, item == items.first {
                            Text(heading)
                                .font(.custom(Typography.mincho, fixedSize: headingSize))
                                .tracking(headingSize * 0.2)
                                .foregroundStyle(Ink.secondary)
                                .offset(y: (headingSize - itemSize) / 4)
                                .accessibilityAddTraits(.isHeader)
                        } else {
                            Color.clear.frame(height: 1)
                        }
                    }
                    .frame(width: headingWidth, alignment: .trailing)

                    Button {
                        screen = item
                        dismiss()
                    } label: {
                        Text(item.label)
                            .font(.custom(Typography.mincho, fixedSize: itemSize))
                            .tracking(item.label.count == 2 ? tracking : tracking / 2)
                    }
                    .buttonStyle(MenuPressStyle(
                        inset: gutter, rowHeight: max(ControlLayout.barHeight, itemSize * 2.5)
                    ))
                    .accessibilityLabel(item.context)
                    .accessibilityAddTraits(item == screen ? .isSelected : [])
                }
            }
        }
    }
}

private struct MenuPressStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    let inset: CGFloat
    let rowHeight: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .controlFeedback(pressed: configuration.isPressed, enabled: enabled)
            .padding(.leading, inset)
            .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
            .contentShape(Rectangle())
    }
}

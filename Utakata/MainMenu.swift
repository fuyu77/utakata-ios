import SwiftUI

struct MainMenu: View {
    @Binding var screen: Screen
    @State private var pressedAt: ContinuousClock.Instant?
    @State private var selection: Screen?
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
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: BottomBar.height, alignment: .leading)
                .background(.white)
        }
        .allowsHitTesting(selection == nil)
        .task(id: selection) {
            guard let selection else { return }
            // 押している時間も含め、短いタップでだけ表示時間を補う。
            let deadline = (pressedAt ?? .now) + .milliseconds(130)
            if deadline > .now {
                do {
                    try await Task.sleep(until: deadline, clock: .continuous)
                } catch {
                    return
                }
            }
            self.selection = nil
            screen = selection
            dismiss()
        }
        .foregroundStyle(Color(white: 0.10))
        .buttonStyle(.plain)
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
                                .font(.custom("HiraMinProN-W3", fixedSize: headingSize))
                                .tracking(headingSize * 0.2)
                                .foregroundStyle(Color(white: 0.32))
                                .accessibilityAddTraits(.isHeader)
                        } else {
                            Color.clear.frame(height: 1)
                        }
                    }
                    .frame(width: headingWidth, alignment: .trailing)

                    Button {
                        selection = item
                    } label: {
                        Text(item.label)
                            .font(.custom("HiraMinProN-W3", fixedSize: itemSize))
                            .tracking(item.label.count == 2 ? tracking : tracking / 2)
                    }
                    .buttonStyle(MenuPressStyle(
                        inset: gutter, rowHeight: max(48, itemSize * 2.5),
                        selected: selection == item,
                        onPress: { down in
                            if selection == nil { pressedAt = down ? .now : nil }
                        }
                    ))
                    .accessibilityLabel(item.context)
                    .accessibilityAddTraits(item == screen ? .isSelected : [])
                }
            }
        }
    }
}

private struct MenuPressStyle: ButtonStyle {
    let inset: CGFloat
    let rowHeight: CGFloat
    let selected: Bool
    let onPress: (Bool) -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minHeight: rowHeight - 4)
            .background {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.black.opacity(configuration.isPressed || selected ? 0.06 : 0))
                    .padding(.horizontal, -16)
            }
            .padding(.leading, inset)
            .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
            .contentShape(Rectangle())
            .onChange(of: configuration.isPressed) { _, down in onPress(down) }
    }
}

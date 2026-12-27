import SwiftUI

struct GlassCapsule: View {
    enum Role { case selection, action }

    let role: Role
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let action = role == .action
        let edge = action && colorScheme == .dark
            ? Color(red: 0.68, green: 0.88, blue: 0.89)
            : Color(red: 0.09, green: 0.23, blue: 0.25)
        let rim = [0.46, 0.31, 0.21, 0.255, 0.35].map { edge.opacity($0 * (action ? 1.5 : 1)) }
        let width: CGFloat = action ? 0.75 : 0.5

        // 左上からの光を想定し、外周と面取り部分で明暗を反転する。
        ZStack {
            Capsule().strokeBorder(
                .linearGradient(colors: rim, startPoint: .leading, endPoint: .trailing),
                lineWidth: width
            )
            Capsule().inset(by: width).strokeBorder(
                .linearGradient(colors: [.white, .clear, edge.opacity(0.14)],
                                startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: 0.8
            )
        }
        .mask {
            LinearGradient(colors: [.black, .black.opacity(0.48), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
        .background {
            if action { Capsule().fill(edge.opacity(0.11)) }
        }
    }
}

struct GlassActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        ZStack {
            GlassCapsule(role: .action)
            configuration.label
                .font(.custom("HiraMinProN-W3", size: 16))
                .tracking(1)
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .frame(minHeight: 34)
        }
        .fixedSize()
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
        .opacity(enabled ? (configuration.isPressed ? 0.45 : 1) : 0.3)
    }
}

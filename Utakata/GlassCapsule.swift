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
    }
}

import SwiftUI

extension View {
    // 開いた紙面を残し、横送り・縦スクロール・拡大の位置を保つ。
    func visible(_ active: Bool) -> some View {
        opacity(active ? 1 : 0)
            .allowsHitTesting(active)
            .accessibilityHidden(!active)
    }
}

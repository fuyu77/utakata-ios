import SwiftUI

struct LikeCount: View {
    let state: LikeState
    var showsSelection = false

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: showsSelection && !state.isLiked ? "heart" : "heart.fill")
                .frame(width: 17)
                .opacity(showsSelection ? 1 : 0.72)
            // いいね後の桁数を確保し、ハートとバー中央の表示幅を保つ。
            ZStack(alignment: .leading) {
                if showsSelection {
                    Text(verbatim: String(state.countWhenLiked)).hidden()
                }
                Text(verbatim: String(state.count))
            }
            .monospacedDigit()
        }
        .contentTransition(.identity)
        .font(.system(size: 14))
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("いいね")
        .accessibilityValue("\(state.count)件")
    }
}

import SwiftUI

struct LikeCount: View {
    let count: Int
    var selected: Bool?

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: selected == false ? "heart" : "heart.fill")
                .frame(width: 17)
                .opacity(selected == nil ? 0.72 : 1)
            // いいね後の桁数を確保し、ハートとバー中央の表示幅を保つ。
            ZStack(alignment: .leading) {
                if let selected {
                    Text(verbatim: String(selected ? count : count + 1)).hidden()
                }
                Text(verbatim: String(count))
            }
            .monospacedDigit()
        }
        .contentTransition(.identity)
        .font(.system(size: 14))
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("いいね")
        .accessibilityValue("\(count)件")
    }
}

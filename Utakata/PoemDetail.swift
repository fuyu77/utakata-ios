import SwiftUI

struct PoemDetail: View {
    @Binding var poem: Poem
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false

    var body: some View {
        VStack(spacing: 0) {
            Paper(verses: [Verse(parts: poem.body)], liked: .constant([]),
                  bottomInset: 0, onReading: { _ in })

            HStack {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
                HStack(spacing: 8) {
                    Text("作成").foregroundStyle(.secondary)
                    Text(poem.createdAt, format: .dateTime.year().month().day().hour().minute())
                }
                .font(.custom("HiraMinProN-W3", size: 14))
                .accessibilityElement(children: .combine)
                Spacer()
                Button { editing = true } label: { BarIcon.pencil }
                    .accessibilityLabel("短歌を編集")
            }
            .padding(.horizontal, 2)
            .frame(minHeight: BottomBar.height)
            .glassEffect(.regular, in: Capsule())
            .padding(.horizontal, 12)
        }
        .tint(.primary)
        .fullScreenCover(isPresented: $editing) {
            PoemEditor(poem: poem) { poem.body = $0 }
        }
    }
}

import SwiftUI

struct PersonalPoems: View {
    @State var poems: [Poem]
    @Binding var composing: Bool
    let onReading: (Bool) -> Void

    @State private var selected: Poem?

    private var newestFirst: [Poem] {
        poems.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        Group {
            if poems.isEmpty {
                Button("短歌を作る") { composing = true }
                    .font(.custom("HiraMinProN-W3", size: 18))
                    .tracking(2)
                    .frame(minHeight: 44)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Paper(verses: newestFirst.map { Verse(parts: $0.body, poemID: $0.id) },
                      liked: .constant([]), bottomInset: 0, onReading: onReading,
                      selectedPoemID: selected?.id,
                      onOpenPoem: { id in selected = poems.first { $0.id == id } })
            }
        }
        // 長い歌の末尾がメニューに重ならないよう、操作欄の上までを紙面にする。
        .padding(.bottom, BottomBar.height)
        .fullScreenCover(isPresented: $composing) {
            PoemEditor { poems.append(Poem(createdAt: .now, body: $0)) }
        }
        .fullScreenCover(item: $selected) { poem in
            PoemDetail(poem: poem) { updated in
                guard let index = poems.firstIndex(where: { $0.id == poem.id }) else { return }
                poems[index] = updated
            } delete: {
                selected = nil
                poems.removeAll { $0.id == poem.id }
                if poems.isEmpty { onReading(false) }
            }
        }
    }
}

#Preview("短歌がないとき") {
    @Previewable @State var composing = false
    PersonalPoems(poems: [], composing: $composing) { _ in }
}

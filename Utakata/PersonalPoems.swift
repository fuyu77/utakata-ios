import SwiftUI

struct PersonalPoems: View {
    @State var poems: [Poem]
    @Binding var composing: Bool
    let onReading: (Bool) -> Void

    var body: some View {
        Group {
            if poems.isEmpty {
                Button("最初の一首を書く") { composing = true }
                    .font(.custom("HiraMinProN-W3", size: 18))
                    .tracking(2)
                    .frame(minHeight: 44)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Paper(verses: poems.map { Verse(parts: $0.body) },
                      liked: .constant([]), bottomInset: 0, onReading: onReading)
            }
        }
        // 長い歌の末尾がメニューに重ならないよう、操作欄の上までを紙面にする。
        .padding(.bottom, BottomBar.height)
        .sheet(isPresented: $composing) {
            NewPoemSheet { poems.insert($0, at: 0) }
        }
    }
}

private struct NewPoemSheet: View {
    let add: (Poem) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .font(.custom("HiraMinProN-W3", size: 19))
                .lineSpacing(10).padding()
                .focused($focused)
                .onAppear { focused = true }
                .navigationTitle("新規作成（終了時に消去）")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("追加") {
                            add(Poem(body: [.text(text)]))
                            dismiss()
                        }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
        }
        .interactiveDismissDisabled()
    }
}

#Preview("短歌がないとき") {
    @Previewable @State var composing = false
    PersonalPoems(poems: [], composing: $composing) { _ in }
}

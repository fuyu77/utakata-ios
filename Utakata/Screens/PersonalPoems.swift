import SwiftUI

struct PersonalPoems: View {
    @Environment(PersonalWorks.self) private var works
    @Binding var composing: Bool
    let onReading: (Bool) -> Void

    var body: some View {
        let poems = works.poemsNewestFirst
        Group {
            if poems.isEmpty {
                Button("短歌を作る") { composing = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear { onReading(false) }
            } else {
                PersonalPoemPaper(poems: poems, onReading: onReading)
            }
        }
        .fullScreenCover(isPresented: $composing) {
            PoemEditor { works.createPoem($0) }
        }
    }
}

#Preview("短歌がないとき") {
    @Previewable @State var composing = false
    PersonalPoems(composing: $composing) { _ in }
        .environment(PersonalWorks(poems: []))
}

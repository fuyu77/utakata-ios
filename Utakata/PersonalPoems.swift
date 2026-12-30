import SwiftUI

struct PersonalPoems: View {
    @Environment(PersonalWorks.self) private var works
    @Binding var composing: Bool
    let onReading: (Bool) -> Void

    var body: some View {
        let poems = works.newestPoemsFirst
        Group {
            if poems.isEmpty {
                Button(WorkType.poem.createLabel) { composing = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onAppear { onReading(false) }
            } else {
                PersonalPaper(poems: poems, onReading: onReading)
            }
        }
        .fullScreenCover(isPresented: $composing) {
            PoemEditor { works.create($0) }
        }
    }
}

#Preview("短歌がないとき") {
    @Previewable @State var composing = false
    PersonalPoems(composing: $composing) { _ in }
        .environment(PersonalWorks(poems: []))
}

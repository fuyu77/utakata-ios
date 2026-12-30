import SwiftUI

struct BookEditor: View {
    var original: Book?
    let save: (Book) -> Void
    @Environment(PersonalWorks.self) private var works
    @State private var choosing = false

    var body: some View {
        WorkEditor(title: "歌集", label: "書名", original: original,
                   empty: Book(title: ""), save: save) { $draft, scroll in
            let candidates = works.newestSequencesFirst.filter { !draft.entries.contains(.sequence($0.id)) }
            Button("連作を選ぶ") {
                scroll.dismissKeyboard()
                choosing = true
            }
            .buttonStyle(ActionStyle(.emphasized))
            .disabled(candidates.isEmpty)
            .fullScreenCover(isPresented: $choosing) {
                OrderedPicker(title: "連作を選ぶ", label: { "\($0.title)、\($0.poemIDs.count)首" },
                              row: { SequenceLabel(sequence: $0) }, candidates: candidates) { ids in
                    draft.entries.append(contentsOf: ids.map(BookEntry.sequence))
                    choosing = false
                }
            }

            VStack(spacing: 0) {
                ForEach(draft.entries) { entry in
                    if case .sequence(let id) = entry, let sequence = works.sequence(id) {
                        HStack(spacing: 4) {
                            Button {
                                scroll.dismissKeyboard()
                                draft.entries.removeAll { $0 == entry }
                            } label: {
                                Image(systemName: "minus.circle").font(.system(size: 16, weight: .light))
                            }
                            .buttonStyle(ActionStyle())
                            .accessibilityLabel("歌集から外す")
                            .accessibilityValue(sequence.title)
                            SequenceLabel(sequence: sequence)
                        }
                        .padding(.vertical, 20)
                    }
                }
            }
        }
    }
}

private struct SequenceLabel: View {
    let sequence: PoemSequence

    var body: some View {
        HStack {
            Text(sequence.title)
                .font(.custom(Typography.mincho, size: Typography.textSize))
                .multilineTextAlignment(.leading)
                .lineSpacing(6)
            Text("\(sequence.poemIDs.count)首")
                .font(Typography.note)
                .foregroundStyle(Ink.secondary)
                .fixedSize()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

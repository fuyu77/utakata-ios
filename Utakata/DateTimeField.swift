import SwiftUI

struct DateTimeField: View {
    let label: String
    let date: Date
    let edit: () -> Void

    var body: some View {
        let timestamp = Text(date, format: .dateTime.year().month().day().hour().minute())
        let title = Text(label).font(Typography.note).foregroundStyle(Ink.secondary)
        let value = timestamp.tracking(0).secondaryActionLabel()

        Button(action: edit) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    title
                    value
                }
                VStack(alignment: .leading, spacing: 8) {
                    title
                    value
                }
            }
        }
        .buttonStyle(ActionStyle())
        .accessibilityLabel(Text(label))
        .accessibilityValue(timestamp)
        .accessibilityHint(Text("\(label)を編集"))
    }
}

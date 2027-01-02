import SwiftUI

struct DateTimeEditor: View {
    let label: String
    @State var date: Date
    let action: String
    let apply: (Date) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            Text(label)
                .font(Typography.question)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 28)
            ScrollView {
                DatePicker(label, selection: $date, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(Ink.primary)
                    .padding(.horizontal, 20)
            }
            HStack(spacing: 0) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("キャンセル")
                Spacer()
                Button(action) {
                    apply(date)
                    dismiss()
                }
                .buttonStyle(ActionStyle(.emphasized))
            }
            .actionBar()
            .padding(.bottom, 8)
        }
        .presentationDetents([.height(540), .large])
    }
}

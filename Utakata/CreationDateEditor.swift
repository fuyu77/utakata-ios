import SwiftUI

struct CreationDateEditor: View {
    @State var date: Date
    let save: (Date) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 12) {
            Text("作成日時")
                .font(Typography.question)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 28)
            ScrollView {
                DatePicker("作成日時", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(Ink.primary)
                    .padding(.horizontal, 20)
            }
            HStack(spacing: 0) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("キャンセル")
                Spacer()
                Button("保存") {
                    save(date)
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

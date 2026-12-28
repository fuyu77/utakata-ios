import SwiftUI

struct PoemDetail: View {
    @State var poem: Poem
    let save: (Poem) -> Void
    let delete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var editingDate = false
    @State private var confirmingDeletion = false

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { bounds in
                ScrollView {
                    VStack(spacing: 0) {
                        Button { editing = true } label: {
                            HorizontalPoem(parts: poem.body)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .accessibilityHint("短歌を編集")
                        .padding(.top, 72)
                        .padding(.bottom, 60)

                        Divider()
                        dateRow.padding(.vertical, 12)
                        Spacer(minLength: 72)

                        Button("この短歌を削除", role: .destructive) { confirmingDeletion = true }
                            .padding(.bottom, 80)
                            .opacity(confirmingDeletion ? 0 : 1)
                    }
                    .buttonStyle(ActionStyle())
                    .frame(maxWidth: 520, minHeight: bounds.size.height)
                    .padding(.horizontal, 28)
                }
            }
            HStack(spacing: 0) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
                Button("短歌を編集") { editing = true }
                    .buttonStyle(ActionStyle(.emphasized))
                    .padding(.trailing, 5)
            }
            .actionBar()
            .padding(.bottom, 8)
        }
        .confirmationModal("この短歌を削除しますか？", isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive, action: delete)
        .sheet(isPresented: $editingDate) {
            CreationDateEditor(date: poem.createdAt) { date in
                poem.createdAt = date
                save(poem)
            }
        }
        .fullScreenCover(isPresented: $editing) {
            PoemEditor(poem: poem) { body in
                poem.body = body
                save(poem)
            }
        }
    }

    private var dateRow: some View {
        Button { editingDate = true } label: {
            HStack(spacing: 12) {
                ViewThatFits(in: .horizontal) {
                    HStack {
                        dateLabel
                        Spacer()
                        timestamp
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        dateLabel
                        timestamp
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                BarIcon.pencil
            }
            .frame(minHeight: ControlLayout.target)
            .contentShape(Rectangle())
        }
        .accessibilityHint("日付と時刻を変更")
    }

    private var dateLabel: some View {
        Text("作成日時")
            .font(Typography.note)
            .foregroundStyle(Ink.secondary)
    }

    private var timestamp: some View {
        Text(poem.createdAt, format: .dateTime.year().month().day().hour().minute())
            .tracking(0)
    }
}

private struct CreationDateEditor: View {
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
                .padding(.trailing, 5)
            }
            .actionBar()
            .padding(.bottom, 8)
        }
        .presentationDetents([.height(540), .large])
    }
}

private struct HorizontalPoem: UIViewRepresentable {
    let parts: [Poem.Part]
    @ScaledMetric(relativeTo: .title2) private var size = 23

    private var text: NSAttributedString {
        let result = NSMutableAttributedString()
        let style = NSMutableParagraphStyle()
        style.lineSpacing = size * 0.8
        for part in parts {
            let base = part.runs.map { run in
                switch run {
                case .text(let value), .combined(let value): value
                }
            }.joined()
            var attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: Typography.mincho, size: size) ?? .systemFont(ofSize: size),
                .paragraphStyle: style,
                .foregroundColor: UIColor.label
            ]
            if let reading = part.reading {
                attributes[.init(kCTRubyAnnotationAttributeName as String)] =
                    CTRubyAnnotationCreateWithAttributes(.auto, .auto, .before, reading as CFString, [:] as CFDictionary)
            }
            result.append(NSAttributedString(string: base, attributes: attributes))
        }
        return result
    }

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 0
        return label
    }

    func updateUIView(_ label: UILabel, context: Context) {
        label.attributedText = text
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UILabel, context: Context) -> CGSize? {
        guard let width = proposal.width else { return nil }
        return uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
    }
}

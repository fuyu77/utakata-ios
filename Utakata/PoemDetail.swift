import SwiftUI

struct PoemDetail: View {
    @State var poem: Poem
    let save: (Poem) -> Void
    let delete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var revising = false
    @State private var editing = false
    @State private var editingDate = false
    @State private var confirmingDeletion = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 40) {
                    Button { editing = true } label: {
                        HorizontalPoem(parts: poem.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .accessibilityLabel(poem.body.map(\.text).joined())
                    .accessibilityHint("本文を編集")

                    VStack(spacing: 0) {
                        Divider()
                        menuRow("推敲") { revising = true }
                        Divider()
                        menuRow("作成日時", value: timestamp) { editingDate = true }
                            .accessibilityHint("作成日時を編集")
                        Divider()
                    }
                }
                .buttonStyle(ActionStyle())
                .frame(maxWidth: 520)
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 24)
            }

            HStack(spacing: 0) {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
                HStack(spacing: ControlLayout.barActionSpacing) {
                    Button(role: .destructive) { confirmingDeletion = true } label: { BarIcon.trash }
                        .accessibilityLabel("この短歌を削除")
                    Button { editing = true } label: { BarIcon.pencil }
                        .accessibilityLabel("短歌を編集")
                }
            }
            .actionBar(title: WorkType.poem.rawValue)
        }
        .accessibilityAction(.escape) { dismiss() }
        .confirmationModal("この短歌を削除しますか？", isPresented: $confirmingDeletion,
                           confirm: "削除する", role: .destructive, action: delete)
        .sheet(isPresented: $editingDate) {
            CreationDateEditor(date: poem.createdAt) { date in
                poem.createdAt = date
                save(poem)
            }
        }
        .fullScreenCover(isPresented: $revising) {
            PoemRevision(poem: poem) { updated in
                poem = updated
                save(updated)
            }
        }
        .fullScreenCover(isPresented: $editing) {
            PoemEditor(parts: poem.body) { body in
                poem.body = body
                save(poem)
            }
        }
    }

    private func menuRow(_ title: String, value: Text? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                let label = Text(title)
                let detail = value?.font(Typography.note).tracking(0).foregroundStyle(Ink.secondary)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        label
                        Spacer(minLength: 0)
                        detail
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        label
                        detail
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.forward")
                    .font(.footnote)
                    .foregroundStyle(Ink.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 16)
        }
        .accessibilityLabel(Text(title))
        .accessibilityValue(value ?? Text(""))
    }

    private var timestamp: Text {
        Text(poem.createdAt, format: .dateTime.year().month().day().hour().minute())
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
            var attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: Typography.mincho, size: size) ?? .systemFont(ofSize: size),
                .paragraphStyle: style,
                .foregroundColor: UIColor.label
            ]
            if let reading = part.reading {
                attributes[.init(kCTRubyAnnotationAttributeName as String)] =
                    CTRubyAnnotationCreateWithAttributes(.auto, .auto, .before, reading as CFString, [:] as CFDictionary)
            }
            result.append(NSAttributedString(string: part.text, attributes: attributes))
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

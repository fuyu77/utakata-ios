import SwiftUI

struct PoemDetail: View {
    @State var poem: Poem
    let save: (Poem) -> Void
    let delete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var editingDate = false
    @State private var confirmingDeletion = false
    @ScaledMetric(relativeTo: .title2) private var size = 23

    private var text: NSAttributedString {
        let result = NSMutableAttributedString()
        let style = NSMutableParagraphStyle()
        style.lineSpacing = size * 0.65
        for part in poem.body {
            let base = part.runs.map { run in
                switch run {
                case .text(let value), .combined(let value): value
                }
            }.joined()
            var attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: "HiraMinProN-W3", size: size) ?? .systemFont(ofSize: size),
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

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
            }
            .padding(.horizontal, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HorizontalPoem(text: text)
                        .padding(.top, 32)
                    HStack {
                        Spacer()
                        Button("短歌を編集") { editing = true }
                            .buttonStyle(GlassActionButtonStyle())
                    }
                    Divider()
                    Button { editingDate = true } label: {
                        ViewThatFits(in: .horizontal) {
                            HStack {
                                Text("作成日時").foregroundStyle(.secondary)
                                Spacer()
                                timestamp
                            }
                            VStack(alignment: .leading, spacing: 8) {
                                Text("作成日時").foregroundStyle(.secondary)
                                timestamp
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("日付と時刻を変更")
                    Divider()
                    Button("この短歌を削除", role: .destructive) { confirmingDeletion = true }
                        .foregroundStyle(.red)
                        .frame(minHeight: 44)
                        .padding(.top, 48)
                        .opacity(confirmingDeletion ? 0 : 1)
                }
                .font(.custom("HiraMinProN-W3", size: 16))
                .padding(.horizontal, 28)
                .padding(.bottom, 32)
            }
        }
        .tint(.primary)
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

    private var timestamp: some View {
        HStack(spacing: 10) {
            Text(poem.createdAt, format: .dateTime.year().month().day().hour().minute())
            Image(systemName: "pencil")
                .font(.system(size: 15, weight: .light))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
    }
}

private struct CreationDateEditor: View {
    @State var date: Date
    let save: (Date) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Button("キャンセル") { dismiss() }
                    .frame(minHeight: 44)
                Spacer()
                Button("保存") {
                    save(date)
                    dismiss()
                }
                .buttonStyle(GlassActionButtonStyle())
            }
            ScrollView {
                DatePicker("作成日時", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    .datePickerStyle(.graphical)
            }
        }
        .padding(20)
        .font(.custom("HiraMinProN-W3", size: 16))
        .tint(.primary)
        .presentationDetents([.height(540), .large])
    }
}

private struct HorizontalPoem: UIViewRepresentable {
    let text: NSAttributedString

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

import SwiftUI

struct PoemDetail: View {
    @State var poem: Poem
    let save: ([Poem.Part]) -> Void
    let delete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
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
                    HStack {
                        Text("作成日時").foregroundStyle(.secondary)
                        Spacer()
                        Text(poem.createdAt, format: .dateTime.year().month().day().hour().minute())
                    }
                    Divider()
                    Button("この短歌を削除", role: .destructive) { confirmingDeletion = true }
                        .foregroundStyle(.red)
                        .frame(minHeight: 44)
                        .padding(.top, 48)
                        .alert("この短歌を削除しますか？", isPresented: $confirmingDeletion) {
                            Button("削除", role: .destructive, action: delete)
                            Button("キャンセル", role: .cancel) {}
                        } message: {
                            Text(text.string)
                        }
                }
                .font(.custom("HiraMinProN-W3", size: 16))
                .padding(.horizontal, 28)
                .padding(.bottom, 32)
            }
        }
        .tint(.primary)
        .fullScreenCover(isPresented: $editing) {
            PoemEditor(poem: poem) { body in
                poem.body = body
                save(body)
            }
        }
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

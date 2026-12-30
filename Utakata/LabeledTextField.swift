import SwiftUI

struct LabeledTextField: View {
    let label: String
    @Binding var text: String
    @FocusState.Binding var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(Typography.note)
                .foregroundStyle(Ink.secondary)
                .accessibilityHidden(true)
            TextField(label, text: $text, prompt: Text(""), axis: .vertical)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit { focused = false }
                .onChange(of: text) { old, value in
                    guard value.contains(where: \.isNewline) else { return }
                    let normalized = value.filter { !$0.isNewline }
                    text = normalized
                    // 改行キーが文字入力として届く場合も入力を完了する。
                    if normalized == old { focused = false }
                }
                .font(.custom(Typography.mincho, size: Typography.textSize))
                .foregroundStyle(Ink.primary)
                .padding(.bottom, 2)
                .overlay(alignment: .bottom) { Divider() }
        }
    }
}

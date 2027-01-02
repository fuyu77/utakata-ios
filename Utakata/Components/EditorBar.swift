import SwiftUI

struct EditorBar: View {
    let title: String
    let close: () -> Void
    let action: String
    let enabled: Bool
    let perform: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: close) { BarIcon.close }
                .accessibilityLabel("閉じる")
            Spacer()
            Button(action, action: perform)
                .buttonStyle(ActionStyle(.emphasized))
                .disabled(!enabled)
        }
        .actionBar(title: title)
        .padding(.bottom, 8)
    }
}

import SwiftUI

extension View {
    func confirmationModal(
        _ title: String, reading: String? = nil, message: String? = nil, isPresented: Binding<Bool>,
        confirm: String, role: ButtonRole, action: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        let cancel = {
            isPresented.wrappedValue = false
            onCancel()
        }
        return actionModal(title, reading: reading, message: message, isPresented: isPresented.wrappedValue, cancel: cancel) {
            let cancelButton = Button("キャンセル", role: .cancel, action: cancel)
                .keyboardShortcut(.cancelAction)
            let confirmButton = Button(confirm, role: role) {
                isPresented.wrappedValue = false
                action()
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    cancelButton
                    Divider()
                    confirmButton
                }
                .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: 0) {
                    cancelButton
                    Divider()
                    confirmButton
                }
            }
        }
    }

    func actionModal(
        _ title: String, reading: String? = nil, message: String? = nil, isPresented: Bool,
        cancel: @escaping () -> Void, @ViewBuilder actions: () -> some View
    ) -> some View {
        let modal = VStack(spacing: 0) {
            VStack(spacing: 10) {
                Text(title)
                    .font(Typography.question)
                    .tracking(0.6)
                    .foregroundStyle(Ink.primary)
                    .accessibilityLabel(Text(reading ?? title))
                    .accessibilityAddTraits(.isHeader)
                if let message {
                    Text(message)
                        .font(Typography.note)
                        .foregroundStyle(Ink.secondary)
                }
            }
            .multilineTextAlignment(.center)
            .lineSpacing(6)
            .padding(.horizontal, 16)
            .padding(.vertical, 26)
            Divider()
            actions().buttonStyle(ActionStyle(.choice))
        }
        .frame(maxWidth: 302)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, cancel)

        return self
            .disabled(isPresented)
            .accessibilityHidden(isPresented)
            .overlay {
                if isPresented {
                    ZStack {
                        Color.black.opacity(0.16)
                            .ignoresSafeArea()
                            .onTapGesture(perform: cancel)
                            .accessibilityHidden(true)
                        ViewThatFits(in: .vertical) {
                            modal.fixedSize(horizontal: false, vertical: true)
                            ScrollView { modal }
                        }
                        .padding(.horizontal, 20)
                    }
                    .ignoresSafeArea(.keyboard)
                }
            }
    }
}

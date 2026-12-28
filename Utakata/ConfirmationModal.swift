import SwiftUI

extension View {
    func confirmationModal(
        _ title: String, isPresented: Binding<Bool>,
        confirm: String, role: ButtonRole, action: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        let cancel = {
            isPresented.wrappedValue = false
            onCancel()
        }
        return self
            .allowsHitTesting(!isPresented.wrappedValue)
            .accessibilityHidden(isPresented.wrappedValue)
            .overlay {
                if isPresented.wrappedValue {
                    ZStack {
                        Color.black.opacity(0.16)
                            .ignoresSafeArea()
                            .onTapGesture(perform: cancel)
                            .accessibilityHidden(true)
                        ConfirmationModal(title: title, confirm: confirm, role: role, cancel: cancel) {
                            isPresented.wrappedValue = false
                            action()
                        }
                        .padding(.horizontal, 20)
                    }
                    .ignoresSafeArea(.keyboard)
                }
            }
    }
}

private struct ConfirmationModal: View {
    let title: String
    let confirm: String
    let role: ButtonRole
    let cancel: () -> Void
    let action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(Typography.question)
                .tracking(0.6)
                .foregroundStyle(Ink.primary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 26)
                .accessibilityAddTraits(.isHeader)
            Divider()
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
            .buttonStyle(ActionStyle(.choice))
        }
        .frame(maxWidth: 302)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, cancel)
    }

    private var cancelButton: some View {
        Button("キャンセル", role: .cancel, action: cancel)
    }

    private var confirmButton: some View {
        Button(confirm, role: role, action: action)
    }
}

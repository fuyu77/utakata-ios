import SwiftUI

extension View {
    func confirmationModal(
        _ title: String, isPresented: Binding<Bool>,
        confirm: String, role: ButtonRole? = nil,
        action: @escaping () -> Void, onCancel: @escaping () -> Void = {}
    ) -> some View {
        let close = {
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
                            .onTapGesture(perform: close)
                            .accessibilityHidden(true)
                        ConfirmationModal(title: title, confirm: confirm, role: role, close: close) {
                            isPresented.wrappedValue = false
                            action()
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .animation(.easeOut(duration: 0.16), value: isPresented.wrappedValue)
    }
}

private struct ConfirmationModal: View {
    let title: String
    let confirm: String
    let role: ButtonRole?
    let close: () -> Void
    let action: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Text(title)
                .font(.custom("HiraMinProN-W3", size: 18))
                .tracking(0.6)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { actions }
                VStack(spacing: 4) { actions }
            }
            .buttonStyle(ModalButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 26)
        .padding(.bottom, 12)
        .frame(maxWidth: 302)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.07), radius: 14, y: 5)
        .accessibilityAction(.escape, close)
    }

    @ViewBuilder private var actions: some View {
        Button("キャンセル", role: .cancel, action: close)
        Button(confirm, role: role, action: action)
    }
}

private struct ModalButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        let destructive = configuration.role == .destructive
        let ink = colorScheme == .dark ? Color(red: 1, green: 0.56, blue: 0.52)
                                       : Color(red: 0.69, green: 0.17, blue: 0.15)
        let color = destructive ? ink : Color.primary
        configuration.label
            .font(.custom("HiraMinProN-W3", size: 16))
            .tracking(0.6)
            .foregroundStyle(color)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 7)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 38)
            .background(color.opacity(configuration.isPressed ? 0.15 : 0.055), in: Capsule())
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

import SwiftUI

extension View {
    func confirmationModal(
        _ title: String, detail: String? = nil, isPresented: Binding<Bool>,
        confirm: String, role: ButtonRole, action: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        let cancel = {
            isPresented.wrappedValue = false
            onCancel()
        }
        return actionModal(title, detail: detail, isPresented: isPresented.wrappedValue, cancel: cancel) {
            let cancelButton = Button("キャンセル", role: .cancel, action: cancel)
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
        _ title: String, detail: String?, isPresented: Bool,
        cancel: @escaping () -> Void, @ViewBuilder actions: () -> some View
    ) -> some View {
        let modal = VStack(spacing: 0) {
            let heading = Text(title)
                .font(Typography.question)
                .tracking(0.6)
                .foregroundStyle(Ink.primary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .accessibilityAddTraits(.isHeader)
            ViewThatFits(in: .vertical) {
                heading.fixedSize(horizontal: false, vertical: true)
                ScrollView { heading }.frame(maxHeight: 100)
            }
            .padding(.top, 26)
            .padding(.bottom, detail == nil ? 26 : 14)
            if let detail {
                let description = Text(detail)
                    .font(Typography.note)
                    .foregroundStyle(Ink.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                ViewThatFits(in: .vertical) {
                    description.fixedSize(horizontal: false, vertical: true)
                    ScrollView { description }.frame(maxHeight: 100)
                }
                .padding(.bottom, 22)
            }
            Divider()
            actions().buttonStyle(ActionStyle(.choice))
        }
        .frame(maxWidth: 302)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, cancel)

        return self
            .allowsHitTesting(!isPresented)
            .accessibilityHidden(isPresented)
            .overlay {
                if isPresented {
                    ZStack {
                        Color.black.opacity(0.16)
                            .ignoresSafeArea()
                            .onTapGesture(perform: cancel)
                            .accessibilityHidden(true)
                        modal.padding(.horizontal, 20)
                    }
                    .ignoresSafeArea(.keyboard)
                }
            }
    }
}

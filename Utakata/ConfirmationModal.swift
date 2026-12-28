import SwiftUI

extension View {
    func confirmationModal(
        _ title: String, isPresented: Binding<Bool>,
        confirm: String, cancel: String = "キャンセル",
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
                        Color.black.opacity(0.24)
                            .ignoresSafeArea()
                            .onTapGesture(perform: close)
                            .accessibilityHidden(true)
                        VStack(spacing: 22) {
                            Text(title)
                                .font(.custom("HiraMinProN-W3", size: 19))
                                .tracking(1)
                                .multilineTextAlignment(.center)
                                .accessibilityAddTraits(.isHeader)
                            let cancelButton = Button(cancel, role: .cancel, action: close)
                                .buttonStyle(GlassActionButtonStyle())
                            let confirmButton = Button(role: .destructive) {
                                isPresented.wrappedValue = false
                                action()
                            } label: {
                                Text(confirm)
                                    .foregroundStyle(.red)
                                    .frame(minWidth: 80, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 24) {
                                    cancelButton
                                    confirmButton
                                }
                                .fixedSize()
                                VStack(spacing: 8) {
                                    cancelButton
                                    confirmButton
                                }
                            }
                        }
                        .font(.custom("HiraMinProN-W3", size: 16))
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                        .padding(.top, 32)
                        .padding(.bottom, 20)
                        .frame(maxWidth: 326)
                        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 28))
                        .padding(.horizontal, 20)
                        .accessibilityAction(.escape, close)
                    }
                }
            }
            .animation(.easeOut(duration: 0.16), value: isPresented.wrappedValue)
    }
}

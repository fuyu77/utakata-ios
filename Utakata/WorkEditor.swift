import SwiftUI

struct EditorScroll {
    @Binding var position: ScrollPosition
    @Binding var geometry: ScrollGeometry?
    let viewport: CGRect
    let dismissKeyboard: () -> Void
}

struct WorkEditor<Work: TitledWork, Content: View>: View {
    let type: WorkType
    let label: String
    let discardMessage: String?
    let content: (Binding<Work>, EditorScroll) -> Content
    let save: (Work) -> Void
    private let isNew: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var original: Work
    @State private var draft: Work
    @State private var focusTitleOnAppear: Bool
    @State private var editingDate = false
    @State private var confirmingDiscard = false
    @State private var resumeTitle = false
    @FocusState private var focused: Bool
    @State private var position = ScrollPosition()
    @State private var viewport = CGRect.zero
    @State private var geometry: ScrollGeometry?

    init(type: WorkType, label: String, original: Work?, empty: @autoclosure () -> Work,
         discardMessage: String? = nil, save: @escaping (Work) -> Void,
         @ViewBuilder content: @escaping (Binding<Work>, EditorScroll) -> Content) {
        self.discardMessage = discardMessage
        self.type = type
        self.label = label
        self.content = content
        let work = original ?? empty()
        let isNew = original == nil
        self.save = save
        self.isNew = isNew
        _original = State(initialValue: work)
        _draft = State(initialValue: work)
        _focusTitleOnAppear = State(initialValue: isNew)
    }

    private var trimmed: Work {
        var result = draft
        result.title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return result
    }

    private func close() {
        if trimmed == original && discardMessage == nil {
            dismiss()
        } else {
            resumeTitle = focused
            focused = false
            confirmingDiscard = true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    LabeledTextField(label: label, text: $draft.title, focused: $focused)
                        .padding(.horizontal, 12)

                    if !isNew {
                        DateTimeField(label: "作成日時", date: draft.createdAt) {
                            focused = false
                            editingDate = true
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                    }

                    content($draft, EditorScroll(position: $position, geometry: $geometry, viewport: viewport) {
                        focused = false
                    })
                }
                .frame(maxWidth: 544)
                .padding(.horizontal, 12)
                .padding(.top, 44)
            }
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { viewport = $0 }
            .scrollPosition($position)
            .onScrollGeometryChange(for: ScrollGeometry.self) { $0 } action: { _, value in
                geometry = value
            }
            .scrollDismissesKeyboard(.immediately)
            EditorBar(title: isNew ? type.createTitle : type.editTitle,
                      close: close, action: "保存", enabled: !trimmed.title.isEmpty) {
                save(trimmed)
            }
        }
        .tint(.primary)
        .onAppear {
            if focusTitleOnAppear {
                focused = true
                focusTitleOnAppear = false
            }
        }
        .accessibilityAction(.escape, close)
        .confirmationModal("変更を破棄しますか？",
                           message: discardMessage,
                           isPresented: $confirmingDiscard,
                           confirm: "破棄する", role: .destructive, action: { dismiss() }) {
            focused = resumeTitle
        }
        .sheet(isPresented: $editingDate) {
            DateTimeEditor(label: "作成日時", date: draft.createdAt, action: "完了") { date in
                draft.createdAt = date
            }
        }
    }
}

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

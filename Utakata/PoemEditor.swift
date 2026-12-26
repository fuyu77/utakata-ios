import SwiftUI

struct PoemEditor: View {
    private let creating: Bool
    private let save: ([Poem.Part]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var input: PoemInput
    @State private var rubyRange: NSRange?
    @State private var reading = ""

    init(poem: Poem? = nil, save: @escaping ([Poem.Part]) -> Void) {
        creating = poem == nil
        self.save = save
        _input = State(initialValue: PoemInput(parts: poem?.body ?? []))
    }

    var body: some View {
        NavigationStack {
            GeometryReader { bounds in
                VStack(spacing: 0) {
                    Paper(verses: [Verse(parts: input.parts)], liked: .constant([]),
                          bottomInset: 0, onReading: { _ in input.view.resignFirstResponder() }, preview: true)
                    Divider()
                    PoemTextView(input: input)
                        .frame(height: min(118, bounds.size.height * 0.31))
                        .overlay(alignment: .topLeading) {
                            if input.parts.isEmpty {
                                Text("ここに一首を書く")
                                    .font(.custom("HiraMinProN-W3", size: 19))
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 10).padding(.leading, 5)
                                    .allowsHitTesting(false)
                            }
                        }
                    tools
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle(creating ? "一首を書く" : "一首を直す")
            .navigationSubtitle("アプリ終了時に消去")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(creating ? "追加" : "完了") {
                        input.view.unmarkText()
                        save(input.parts)
                        dismiss()
                    }
                    .disabled(input.isBlank)
                }
            }
        }
        .interactiveDismissDisabled()
        .task { input.view.becomeFirstResponder() }
        .alert("ルビ", isPresented: Binding(get: { rubyRange != nil }, set: { if !$0 { rubyRange = nil } }),
               presenting: rubyRange) { range in
            TextField("読み", text: $reading)
            Button("取消", role: .cancel) { input.view.becomeFirstResponder() }
            Button("決定") {
                input.setRuby(reading, in: range)
                input.view.becomeFirstResponder()
            }
            .disabled(reading.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        } message: { range in
            Text((input.view.text as NSString).substring(with: range))
        }
    }

    private var tools: some View {
        HStack(spacing: 12) {
            Group {
                Button("ルビ") {
                    reading = input.reading ?? ""
                    rubyRange = input.target
                }
                Button("縦中横") { input.combine() }
                if input.hasNotation {
                    Button("解除") { input.clear() }
                }
            }
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .disabled(input.target.length == 0)
            Spacer()
            Button {
                if input.focused { input.view.resignFirstResponder() }
                else { input.view.becomeFirstResponder() }
            } label: {
                Image(systemName: input.focused ? "keyboard.chevron.compact.down" : "keyboard")
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(input.focused ? "キーボードを閉じる" : "キーボードを開く")
        }
        .font(.callout)
        .tint(.primary)
    }
}

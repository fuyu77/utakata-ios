import SwiftUI

struct BookContents: View {
    struct Location: Identifiable {
        let id: UUID?
    }

    let title: String
    let sections: [BookSection]
    let current: UUID?
    let select: (UUID?) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(spacing: 0) {
                        row(title, id: nil, position: 0)
                        ForEach(Array(sections.enumerated()), id: \.element.id) { index, entry in
                            row(entry.label, id: entry.id, position: index + 1)
                        }
                    }
                    .frame(maxWidth: 520)
                    .padding(24)
                }
                .onAppear {
                    if let current { reader.scrollTo(current, anchor: .center) }
                }
            }
            HStack {
                Button { dismiss() } label: { BarIcon.close }
                    .accessibilityLabel("閉じる")
                Spacer()
            }
            .actionBar(title: "目次")
        }
        .accessibilityAction(.escape) { dismiss() }
    }

    private func row(_ label: String, id: UUID?, position: Int) -> some View {
        Button { select(id) } label: {
            HStack(spacing: 12) {
                Circle()
                    .frame(width: 5, height: 5)
                    .opacity(current == id ? 1 : 0)
                Text(label)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(5)
                    .font(.custom(Typography.mincho, size: id == nil ? 22 : Typography.textSize))
                    .multilineTextAlignment(.leading)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(ActionStyle())
        .accessibilityLabel(position == 0 ? "タイトル、\(label)" : "\(position)番目、\(label)")
        .accessibilityAddTraits(current == id ? .isSelected : [])
    }
}

extension View {
    func bookContents(title: String, sections: [BookSection], navigation: BookNavigation) -> some View {
        @Bindable var navigation = navigation
        return fullScreenCover(item: $navigation.contentsLocation) { location in
            BookContents(title: title, sections: sections, current: location.id) { id in
                navigation.go(to: id)
                navigation.contentsLocation = nil
            }
        }
    }
}

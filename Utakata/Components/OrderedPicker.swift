import SwiftUI

struct OrderedPicker<Item: Identifiable, Row: View>: View {
    let title: String
    let label: (Item) -> String
    @ViewBuilder let row: (Item) -> Row
    let candidates: [Item]
    let add: ([Item.ID]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selection: [Item.ID] = []

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(candidates) { item in
                        let index = selection.firstIndex(of: item.id)
                        Button {
                            if let index {
                                selection.remove(at: index)
                            } else {
                                selection.append(item.id)
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Circle()
                                    .strokeBorder(index == nil ? Ink.secondary : Ink.primary, lineWidth: 1)
                                    .frame(width: 21, height: 21)
                                    .overlay {
                                        if let index {
                                            Text(String(index + 1))
                                                .font(Typography.note)
                                                .tracking(0)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.5)
                                        }
                                    }
                                    .frame(width: ControlLayout.target)
                                row(item)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 20)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel(label(item))
                        .accessibilityValue(index.map { "\($0 + 1)番目" } ?? "未選択")
                        .accessibilityAddTraits(index == nil ? [] : .isSelected)
                    }
                }
                .buttonStyle(ActionStyle())
                .frame(maxWidth: 544)
                .padding(.horizontal, 12)
                .padding(.top, 24)
            }
            EditorBar(title: title, close: { dismiss() }, action: "追加", enabled: !selection.isEmpty) {
                add(selection)
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }
}

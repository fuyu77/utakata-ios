import SwiftUI

struct WorkList<Work: TitledWork>: View {
    let works: [Work]
    let createLabel: String
    let create: () -> Void
    let open: (Work.ID) -> Void

    var body: some View {
        Group {
            if works.isEmpty {
                Button(createLabel, action: create)
                    .buttonStyle(ActionStyle(.emphasized))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                WorkRows(works: works.sorted { $0.createdAt > $1.createdAt }, open: { open($0.id) }) { work in
                    WorkTitle(title: work.title)
                }
            }
        }
    }
}

struct WorkTitle: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.custom(Typography.mincho, size: Typography.textSize))
            .lineSpacing(6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct WorkRows<Work: Identifiable, Row: View>: View {
    let works: [Work]
    let open: (Work) -> Void
    @ViewBuilder let row: (Work) -> Row

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(works) { work in
                    Button { open(work) } label: {
                        row(work)
                            .multilineTextAlignment(.leading)
                            .padding(.vertical, 16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                }
            }
            .buttonStyle(ActionStyle())
            .frame(maxWidth: 520)
            .padding(.horizontal, 28)
            .padding(.top, 24)
            .padding(.bottom, ControlLayout.barHeight + 24)
        }
    }
}

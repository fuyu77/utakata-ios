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
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(works.sorted { $0.createdAt > $1.createdAt }) { work in
                            Button {
                                open(work.id)
                            } label: {
                                Text(work.title)
                                    .font(.custom(Typography.mincho, size: Typography.textSize))
                                    .multilineTextAlignment(.leading)
                                    .lineSpacing(6)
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
    }
}

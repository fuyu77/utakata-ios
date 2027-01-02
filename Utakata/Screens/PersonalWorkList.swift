import SwiftUI

struct PersonalWorkList<Work: TitledWork>: View {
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
                WorkRows(works: works, open: { open($0.id) }) { work in
                    WorkTitle(title: work.title)
                }
            }
        }
    }
}

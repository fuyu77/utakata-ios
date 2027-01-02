import SwiftUI

struct FeedPages<Content: View>: View {
    let selection: Feed
    @ViewBuilder let page: (Feed) -> Content
    @State private var visited: [Feed] = [.featured]

    var body: some View {
        ZStack {
            ForEach(visited, id: \.self) { tab in
                page(tab).visible(selection == tab)
            }
        }
        .onChange(of: selection) { _, tab in
            if !visited.contains(tab) { visited.append(tab) }
        }
    }
}

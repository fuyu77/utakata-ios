import SwiftUI

@main
struct UtakataApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
    }
}

private struct RootView: View {
    @State private var sharedWorks = SharedWorks.sample()
    @State private var works = PersonalWorks(poems: SamplePoems.personal)

    var body: some View {
        MainView()
            .environment(works)
            .environment(sharedWorks)
    }
}

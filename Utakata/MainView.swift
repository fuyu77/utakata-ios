import SwiftUI

struct MainView: View {
    @State private var works = PersonalWorks(poems: SamplePoems.personal)
    @State private var screen = Screen.shared(.poem)
    @State private var selections: [Screen: ScreenTab] = [:]
    @State private var showingMenu = false
    @State private var composing = false
    @State private var showingSequence = false
    @State private var minimized = false
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    private var tab: ScreenTab? {
        selections[screen] ?? screen.tabs.first
    }

    private var center: BottomBar.Center {
        guard let tab else { return .title(screen.label) }
        return .tabs(screen.tabs, selection: tab) { selections[screen] = $0 }
    }

    private var selectedFeed: Feed {
        if case .feed(let feed) = selections[.shared(.poem)] { return feed }
        return .featured
    }

    private var colorScheme: ColorScheme? {
        if case .personal = screen { return nil }
        return .light
    }

    private var pencil: BottomBar.Pencil? {
        switch screen {
        case .personal(.poem):
            .init(label: "短歌を作る") { composing = true }
        case .personal(.sequence):
            .init(label: "連作を作る") { showingSequence = true }
        case .shared:
            .init(label: Screen.personal(.poem).context) { screen = .personal(.poem) }
        default:
            nil
        }
    }

    var body: some View {
        ZStack {
            SharedPoems(selection: selectedFeed) { reading in
                if screen == .shared(.poem) { minimized = reading }
            }
            .visible(screen == .shared(.poem))

            PersonalPoems(composing: $composing) { reading in
                if screen == .personal(.poem) { minimized = reading }
            }
            .visible(screen == .personal(.poem))

            PersonalSequences(isPresented: $showingSequence)
                .visible(screen == .personal(.sequence))

            switch screen {
            case .shared(.poem), .personal(.poem), .personal(.sequence):
                EmptyView()
            default:
                Text([screen.context, tab?.label].compactMap { $0 }.joined(separator: "　／　"))
                    .font(.custom(Typography.mincho, size: 17))
                    .foregroundStyle(Ink.secondary)
            }
        }
        .overlay(alignment: .bottom) {
            BottomBar(
                center: center,
                compact: minimized && !voiceOver,
                openMenu: {
                    minimized = false
                    showingMenu = true
                },
                pencil: pencil
            )
        }
        .onChange(of: screen) { minimized = false }
        .onChange(of: tab) { minimized = false }
        .onChange(of: voiceOver) { minimized = false }
        .tint(.primary)
        .environment(works)
        .preferredColorScheme(colorScheme)
        .fullScreenCover(isPresented: $showingMenu) {
            MainMenu(screen: $screen)
        }
    }
}

private struct SharedPoems: View {
    let selection: Feed
    let onReading: (Bool) -> Void
    @State private var liked = Set<Int>()
    @State private var visited: [Feed] = [.featured]

    private func verses(for tab: Feed) -> [Verse] {
        switch tab {
        case .recent: SamplePoems.recent
        case .following: SamplePoems.following
        case .featured: SamplePoems.featured
        }
    }

    var body: some View {
        ZStack {
            ForEach(visited, id: \.self) { tab in
                Paper(verses: verses(for: tab), liked: $liked) { reading in
                    if selection == tab { onReading(reading) }
                }
                .visible(selection == tab)
            }
        }
        .onChange(of: selection) { _, tab in
            if !visited.contains(tab) { visited.append(tab) }
        }
    }
}

private extension View {
    // 開いた紙面を残し、横送り・縦スクロール・拡大の位置を保つ。
    func visible(_ active: Bool) -> some View {
        opacity(active ? 1 : 0)
            .allowsHitTesting(active)
            .accessibilityHidden(!active)
    }
}

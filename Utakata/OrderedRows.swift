import SwiftUI

struct OrderedRows<Item: Identifiable, Row: View>: View where Item.ID: Sendable {
    @Binding var items: [Item]
    let scroll: EditorScroll
    let label: (Item) -> String
    @ViewBuilder let row: (Item) -> Row

    private let iconFont = Font.system(size: 16, weight: .light)
    @State private var frames: [Item.ID: CGRect] = [:]
    @State private var drag: Drag?
    @GestureState private var dragging = false

    private struct Drag {
        let id: Item.ID
        let startOffset: CGFloat
        var value: DragGesture.Value
    }

    private var translation: CGFloat {
        guard let drag else { return 0 }
        return drag.value.translation.height + (scroll.geometry?.contentOffset.y ?? 0) - drag.startOffset
    }

    // 移動方向の端が隣の行の中央を越えたら、移動する行の高さだけずらす。
    private func shift(_ id: Item.ID) -> CGFloat {
        guard let drag, let source = frames[drag.id], let row = frames[id] else { return 0 }
        if row.midY > source.midY && row.midY < source.maxY + translation { return -source.height }
        if row.midY < source.midY && row.midY > source.minY + translation { return source.height }
        return 0
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(items) { item in
                let moving = drag?.id == item.id
                let displacement = shift(item.id)
                HStack(spacing: 4) {
                    row(item)
                    if items.count > 1 { handle(item) }
                }
                .foregroundStyle(Ink.primary)
                .padding(.vertical, 20)
                .background {
                    if moving {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(uiColor: .systemBackground))
                            .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
                    }
                }
                .offset(y: moving ? translation : displacement)
                .animation(drag == nil ? nil : .snappy(duration: 0.2), value: displacement)
                .zIndex(moving ? 1 : 0)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("orderedRows")) } action: {
                    frames[item.id] = $0
                }
            }
        }
        .scrollTargetLayout()
        .coordinateSpace(name: "orderedRows")
        .onChange(of: dragging) {
            if !dragging { drag = nil }
        }
        .task(id: drag?.id) {
            guard drag != nil else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(16))
                scrollAtEdge()
            }
        }
    }

    private func handle(_ item: Item) -> some View {
        Image(systemName: "line.3.horizontal")
            .font(iconFont)
            .frame(width: ControlLayout.target, height: ControlLayout.target)
            .contentShape(Rectangle())
            .highPriorityGesture(reorder(item.id))
            .accessibilityLabel("収録順を変更")
            .accessibilityValue(label(item))
            .accessibilityActions {
                if items.first?.id != item.id {
                    Button("上へ") { move(item.id, by: -1) }
                }
                if items.last?.id != item.id {
                    Button("下へ") { move(item.id, by: 1) }
                }
            }
    }

    private func reorder(_ id: Item.ID) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($dragging) { _, active, _ in active = true }
            .onChanged { value in
                if drag == nil {
                    scroll.dismissKeyboard()
                    drag = Drag(id: id, startOffset: scroll.geometry?.contentOffset.y ?? 0, value: value)
                } else {
                    drag?.value = value
                }
            }
            .onEnded { _ in
                defer { drag = nil }
                let distance = items.reduce(0) { count, other in
                    let delta = shift(other.id)
                    return count + (delta < 0 ? 1 : delta > 0 ? -1 : 0)
                }
                move(id, by: distance)
            }
    }

    private func move(_ id: Item.ID, by distance: Int) {
        guard distance != 0, let index = items.firstIndex(where: { $0.id == id }),
              items.indices.contains(index + distance) else { return }
        scroll.dismissKeyboard()
        items.move(fromOffsets: [index], toOffset: index + distance + (distance > 0 ? 1 : 0))
        scroll.position.scrollTo(id: id)
    }

    private func scrollAtEdge() {
        guard let drag, let geometry = scroll.geometry else { return }
        let y = drag.value.location.y
        let edge = ControlLayout.target
        let speed = min(0, y - scroll.viewport.minY - edge) + max(0, y - scroll.viewport.maxY + edge)
        guard speed != 0 else { return }
        let limit = max(0, geometry.contentSize.height - scroll.viewport.height)
        let next = geometry.contentOffset.y + geometry.contentInsets.top + min(8, max(-8, speed / 5))
        scroll.position.scrollTo(y: min(limit, max(0, next)))
    }
}

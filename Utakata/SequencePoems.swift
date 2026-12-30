import SwiftUI

struct SequencePoems: View {
    let poems: [Poem]
    @Binding var ids: [Poem.ID]
    @Binding var position: ScrollPosition
    @Binding var geometry: ScrollGeometry?
    let viewport: CGRect
    let dismissKeyboard: () -> Void

    private let iconFont = Font.system(size: 16, weight: .light)
    @State private var frames: [Poem.ID: CGRect] = [:]
    @State private var drag: Drag?
    @GestureState private var dragging = false

    private struct Drag {
        let id: Poem.ID
        let startOffset: CGFloat
        var value: DragGesture.Value
    }

    private var translation: CGFloat {
        guard let drag else { return 0 }
        return drag.value.translation.height + (geometry?.contentOffset.y ?? 0) - drag.startOffset
    }

    // 移動方向の端が隣の歌の中央を越えたら、その歌を一首分ずらす。
    private func shift(_ id: Poem.ID) -> CGFloat {
        guard let drag, let source = frames[drag.id], let row = frames[id] else { return 0 }
        if row.midY > source.midY && row.midY < source.maxY + translation { return -source.height }
        if row.midY < source.midY && row.midY > source.minY + translation { return source.height }
        return 0
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(poems) { poem in
                let moving = drag?.id == poem.id
                let displacement = shift(poem.id)
                row(poem)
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
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("poems")) } action: {
                        frames[poem.id] = $0
                    }
            }
        }
        .coordinateSpace(name: "poems")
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

    private func row(_ poem: Poem) -> some View {
        HStack(spacing: 4) {
            Button {
                dismissKeyboard()
                ids.removeAll { $0 == poem.id }
            } label: {
                Image(systemName: "minus.circle").font(iconFont)
            }
            .buttonStyle(ActionStyle())
            .accessibilityLabel("連作から外す")
            .accessibilityValue(poem.body.map(\.text).joined())

            HorizontalPoem(parts: poem.body)
                .frame(maxWidth: .infinity, alignment: .leading)

            if ids.count > 1 {
                Image(systemName: "line.3.horizontal")
                    .font(iconFont)
                    .frame(width: ControlLayout.target, height: ControlLayout.target)
                    .contentShape(Rectangle())
                    .highPriorityGesture(reorder(poem.id))
                    .accessibilityLabel("収録順を変更")
                    .accessibilityValue(poem.body.map(\.text).joined())
                    .accessibilityActions {
                        if ids.first != poem.id {
                            Button("上へ") { move(poem.id, by: -1) }
                        }
                        if ids.last != poem.id {
                            Button("下へ") { move(poem.id, by: 1) }
                        }
                    }
            }
        }
        .foregroundStyle(Ink.primary)
    }

    private func reorder(_ id: Poem.ID) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($dragging) { _, active, _ in active = true }
            .onChanged { value in
                if drag == nil {
                    dismissKeyboard()
                    drag = Drag(id: id, startOffset: geometry?.contentOffset.y ?? 0, value: value)
                } else {
                    drag?.value = value
                }
            }
            .onEnded { _ in
                defer { drag = nil }
                let distance = ids.reduce(0) { count, other in
                    let delta = shift(other)
                    return count + (delta < 0 ? 1 : delta > 0 ? -1 : 0)
                }
                move(id, by: distance)
            }
    }

    private func move(_ id: Poem.ID, by distance: Int) {
        guard distance != 0, let index = ids.firstIndex(of: id), ids.indices.contains(index + distance) else { return }
        dismissKeyboard()
        ids.move(fromOffsets: [index], toOffset: index + distance + (distance > 0 ? 1 : 0))
    }

    private func scrollAtEdge() {
        guard let drag, let geometry else { return }
        let y = drag.value.location.y
        let edge = ControlLayout.target
        let speed = min(0, y - viewport.minY - edge) + max(0, y - viewport.maxY + edge)
        guard speed != 0 else { return }
        let limit = max(0, geometry.contentSize.height - viewport.height)
        let next = geometry.contentOffset.y + geometry.contentInsets.top + min(8, max(-8, speed / 5))
        position.scrollTo(y: min(limit, max(0, next)))
    }
}

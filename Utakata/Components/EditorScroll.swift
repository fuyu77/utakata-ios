import SwiftUI

struct EditorScroll {
    @Binding var position: ScrollPosition
    @Binding var geometry: ScrollGeometry?
    let viewport: CGRect
    let dismissKeyboard: () -> Void
}

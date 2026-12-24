import Foundation

struct Poem: Identifiable {
    enum Part: Equatable {
        case text(String)
        case ruby(String, String)
        case combined(String)
    }

    let id = UUID()
    var body: [Part]
    var alternatives: [[Part]] = []
}

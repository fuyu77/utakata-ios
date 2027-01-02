import Observation
import WebKit

// 詳細を閉じると紙面と一緒に閲覧位置も破棄する。
@Observable
final class BookNavigation {
    struct Location: Identifiable {
        let id: UUID?
    }

    @ObservationIgnored weak var web: WKWebView?
    var contentsLocation: Location?

    func openContents() {
        current { [weak self] id in
            self?.contentsLocation = Location(id: id)
        }
    }

    private func current(_ completion: @escaping (UUID?) -> Void) {
        guard let web else { completion(nil); return }
        web.evaluateJavaScript("currentSection()?.id ?? ''") { value, _ in
            completion((value as? String).flatMap(UUID.init(uuidString:)))
        }
    }

    func go(to id: UUID?) {
        web?.callAsyncJavaScript("goToSection(id)", arguments: ["id": id?.uuidString ?? ""],
                                 in: nil, in: .page)
    }
}

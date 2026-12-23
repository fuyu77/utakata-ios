import SwiftUI
import WebKit

struct Poet: Equatable {
    let name: String
    let avatar: Avatar

    enum Avatar {
        case sea, hills, sunset, flower, moon, leaf

        func svg(escapedName: String) -> String {
            let sky: String
            let motif: String
            switch self {
            case .sea:
                sky = "#b8dbe3"
                motif = ##"<path fill="#387891" d="M0 12Q5 9 11 12T22 12V22H0Z"/><path fill="white" d="M6 11L12 3V11Z"/>"##
            case .hills:
                sky = "#eee2bd"
                motif = ##"<path fill="#739575" d="M0 18L8 5L22 22H0Z"/><path fill="#395f51" d="M3 22L18 7L22 12V22Z"/>"##
            case .sunset:
                sky = "#f6ceb1"
                motif = ##"<circle fill="#d35b38" cx="14" cy="10" r="6"/><path fill="#9b6266" d="M0 14H22V22H0Z"/>"##
            case .flower:
                sky = "#bd7187"
                motif = ##"<path fill="#ffe4dc" d="M11 9C2 0 1 14 9 11C0 20 14 21 11 13C20 22 21 8 13 11C22 2 8 1 11 9Z"/>"##
            case .moon:
                sky = "#343f66"
                motif = ##"<path fill="#fff1bd" d="M15 4A8 8 0 1 0 18 15A8 8 0 0 1 15 4Z"/>"##
            case .leaf:
                sky = "#d4deae"
                motif = ##"<path fill="#4b7954" d="M4 18Q2 4 18 4Q18 20 4 18L13 9Z"/>"##
            }
            return """
            <svg class="author" role="img" viewBox="0 0 22 22" width="22" height="22">
              <title>\(escapedName)</title>
              <rect width="22" height="22" fill="\(sky)"/>\(motif)
            </svg>
            """
        }
    }
}

struct Verse: Equatable {
    enum Part: Equatable {
        case text(String)
        case ruby(String, String)
        case combined(String)

        var text: String {
            switch self {
            case .text(let value), .ruby(let value, _), .combined(let value): value
            }
        }
    }

    let parts: [Part]
    let caption: String?
    struct Publication: Equatable {
        let id: Int
        let poet: Poet
        let likes: Int
    }

    let publication: Publication?

    init(parts: [Part], caption: String? = nil, publication: Publication? = nil) {
        self.parts = parts
        self.caption = caption
        self.publication = publication
    }

    init(text: String, caption: String) {
        self.init(parts: [.text(text)], caption: caption)
    }

    var html: String {
        func escape(_ value: String) -> String {
            value.replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;")
        }
        let body = parts.map { part in
            switch part {
            case .text(let text): escape(text)
            case .ruby(let text, let reading): "<ruby>\(escape(text))<rt>\(escape(reading))</rt></ruby>"
            case .combined(let digits): "<span>\(escape(digits))</span>"
            }
        }.joined()
        let footer: String
        if let publication {
            let poet = publication.poet
            footer = """
            <footer class="publication">
              <button type="button" aria-pressed="false" data-id="\(publication.id)" data-count="\(publication.likes)">
                <svg aria-hidden="true" width="16" height="16" viewBox="0 0 16 16">
                  <path d="M8 14C6 12 1 9 1 5.5A3.8 3.8 0 0 1 8 3.5A3.8 3.8 0 0 1 15 5.5C15 9 10 12 8 14Z"/>
                </svg>
                <span>\(publication.likes)</span>
              </button>
              <button data-author="\(publication.id)" aria-label="\(escape(poet.name))の歌人ページ">
                \(poet.avatar.svg(escapedName: escape(poet.name)))
              </button>
            </footer>
            """
        } else {
            footer = caption.map { "<footer>\(escape($0))</footer>" } ?? ""
        }
        if let publication {
            return """
            <article><button class="poem" data-poem="\(publication.id)">\(body)</button>\(footer)</article>
            """
        }
        return "<article><div>\(body)</div>\(footer)</article>"
    }
}

struct Paper: UIViewRepresentable {
    let verses: [Verse]
    @Binding var liked: Set<Int>
    var reservesBarSpace = true
    var onOpen: ((ReadingDestination) -> Void)? = nil
    let onReading: (Bool) -> Void
    static let barHeight: CGFloat = 48

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler, UIScrollViewDelegate {
        var previous: [Verse]?
        var liked = Set<Int>()
        var onOpen: ((ReadingDestination) -> Void)?
        var onLike: ((Int) -> Void)?

        private enum ScrollLock {
            case horizontal(y: CGFloat)
            case vertical(x: CGFloat)

            func constrained(_ point: CGPoint) -> CGPoint {
                switch self {
                case .horizontal(let y): CGPoint(x: point.x, y: y)
                case .vertical(let x): CGPoint(x: x, y: point.y)
                }
            }
        }

        private var scrollLock: ScrollLock?
        var onReading: ((Bool) -> Void)?
        private var dragOriginY: CGFloat?

        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            scrollLock = nil
            dragOriginY = scrollView.contentOffset.y
            guard !scrollView.isZooming, scrollView.zoomScale == 1,
                  scrollView.contentSize.width > scrollView.bounds.width,
                  scrollView.contentSize.height > scrollView.bounds.height else { return }

            let pan = scrollView.panGestureRecognizer
            let delta = pan.translation(in: scrollView)
            let direction = delta == .zero ? pan.velocity(in: scrollView) : delta
            let offset = scrollView.contentOffset
            // 斜めの操作は横送りを優先。跳ね返りの途中で触れた場合も余白を固定しない。
            if abs(direction.y) > abs(direction.x) * 1.5 {
                let maxX = scrollView.contentSize.width - scrollView.bounds.width
                scrollLock = .vertical(x: min(max(offset.x, 0), maxX))
            } else {
                let maxY = scrollView.contentSize.height - scrollView.bounds.height
                scrollLock = .horizontal(y: min(max(offset.y, 0), maxY))
            }
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard !scrollView.isZooming else { return }
            if let scrollLock {
                let point = scrollLock.constrained(scrollView.contentOffset)
                if point != scrollView.contentOffset { scrollView.contentOffset = point }
            }

            // 横送りではバーを動かさず、縦の読み進めと戻りだけに反応する。
            guard scrollView.isDragging, let originY = dragOriginY else { return }
            if case .horizontal = scrollLock { return }
            let maxY = max(0, scrollView.contentSize.height - scrollView.bounds.height)
            let y = min(max(scrollView.contentOffset.y, 0), maxY)
            let dy = y - min(max(originY, 0), maxY)
            if abs(dy) >= 22 || (y == 0 && dy < 0) {
                dragOriginY = y
                onReading?(dy > 0)
            }
        }

        func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint,
                                       targetContentOffset target: UnsafeMutablePointer<CGPoint>) {
            if let scrollLock { target.pointee = scrollLock.constrained(target.pointee) }
        }

        func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
            if !decelerate { scrollLock = nil }
        }

        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            scrollLock = nil
        }

        func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
            scrollLock = nil
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "showBar" {
                onReading?(false)
                return
            }
            guard let id = message.body as? Int, Catalog.poems.indices.contains(id) else { return }
            switch message.name {
            case "poem": onOpen?(.poem(id))
            case "author": onOpen?(.poet(Catalog.poems[id].poetIndex))
            case "like": onLike?(id)
            default: break
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            updateLikes(in: webView)
        }

        func updateLikes(in web: WKWebView) {
            web.callAsyncJavaScript("""
                for (const button of document.querySelectorAll('button[data-id]')) {
                    const pressed = liked.includes(Number(button.dataset.id));
                    const count = Number(button.dataset.count) + Number(pressed);
                    button.setAttribute('aria-pressed', String(pressed));
                    button.setAttribute('aria-label', 'いいね ' + count + '件');
                    button.querySelector('span').textContent = count;
                }
                """, arguments: ["liked": Array(liked)], in: nil, in: .page)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView()
        for name in ["like", "showBar", "poem", "author"] {
            web.configuration.userContentController.add(context.coordinator, name: name)
        }
        web.navigationDelegate = context.coordinator
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.delegate = context.coordinator
        web.scrollView.showsHorizontalScrollIndicator = false
        web.isOpaque = false
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.onOpen = onOpen
        context.coordinator.onReading = onReading
        context.coordinator.onLike = { id in
            if !liked.insert(id).inserted { liked.remove(id) }
        }
        let likesChanged = context.coordinator.liked != liked
        context.coordinator.liked = liked
        if context.coordinator.previous == verses {
            if likesChanged { context.coordinator.updateLikes(in: web) }
            return
        }
        context.coordinator.previous = verses
        let bottomInset = reservesBarSpace ? Self.barHeight : 0
        web.loadHTMLString("""
        <!doctype html>
        <html lang="ja" dir="rtl">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <style>
        :root { color-scheme:light dark; -webkit-text-size-adjust:100% }
        body {
          margin:0; display:flex; width:max-content; min-width:100%;
          justify-content:center; align-items:flex-start; box-sizing:border-box; padding:27px 13.5px calc(23px + \(bottomInset)px);
          font:18px "Hiragino Mincho ProN",serif; color:#191919;
        }
        @media (prefers-color-scheme: dark) { body { color:#efefed } }
        article {
          direction:ltr; display:flex; flex-direction:column;
          align-items:center; flex:0 0 63px; min-width:0; min-height:calc(100svh - 50px - \(bottomInset)px);
        }
        .poem {
          appearance:none; background:none; border:0; padding:0; color:inherit; font:inherit;
          -webkit-tap-highlight-color:transparent;
        }
        article > div, .poem {
          writing-mode:vertical-rl; white-space:pre; line-height:63px;
          font-kerning:none; font-variant-east-asian:full-width;
        }
        rt { font-size:9px }
        article > div span, .poem span { text-combine-upright:all; -webkit-text-combine:horizontal }
        footer { margin-top:auto; padding-top:20px; font-size:12px }
        footer:not(.publication) { opacity:.72 }
        .publication { display:flex; flex-direction:column; align-items:center; gap:0; padding-top:11px }
        .publication button[data-author] { margin:0 0 -11px }
        .author { border-radius:7px }
        .publication button {
          -webkit-tap-highlight-color:transparent;
          -webkit-user-select:none; user-select:none;
          display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px;
          width:46px; height:44px; padding:0; border:0; background:none;
          font:12px/1 -apple-system,sans-serif; color:#666b70; touch-action:manipulation;
        }
        button[data-id] svg { fill:none; stroke:currentColor; stroke-width:1.55; stroke-linejoin:round }
        .publication button:active svg { transform:scale(.88) }
        button[aria-pressed="true"] { color:#d45972 }
        button[aria-pressed="true"] svg { fill:currentColor }
        </style>
        <body>
        \(verses.map(\.html).joined())
        <script>
        document.addEventListener('click', event => {
            const button = event.target.closest('button');
            const handlers = window.webkit.messageHandlers;
            if (!button) handlers.showBar.postMessage(null);
            else if (button.hasAttribute('data-poem')) handlers.poem.postMessage(Number(button.dataset.poem));
            else if (button.hasAttribute('data-author')) handlers.author.postMessage(Number(button.dataset.author));
        });
        for (const button of document.querySelectorAll('button[data-id]')) {
            button.onclick = () => window.webkit.messageHandlers.like.postMessage(Number(button.dataset.id));
        }
        </script>
        </body></html>
        """, baseURL: nil)
    }
}

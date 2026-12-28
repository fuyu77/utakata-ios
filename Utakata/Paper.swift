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
    let parts: [Poem.Part]
    var publication: Publication?
    var poemID: Poem.ID?
    var draft: Draft?

    struct Draft: Equatable {
        let index: Int
        let inList: Bool
    }

    struct Publication: Equatable {
        let id: Int
        let poet: Poet
        let likes: Int
    }

    var html: String {
        func escape(_ value: String) -> String {
            value.replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;")
        }
        let body = parts.map { part in
            let base = part.runs.map { run in
                switch run {
                case .text(let text): escape(text)
                case .combined(let text): "<span class='combined'>\(escape(text))</span>"
                }
            }.joined()
            guard let reading = part.reading else { return base }
            return "<ruby>\(base)<rt>\(escape(reading))</rt></ruby>"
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
              \(poet.avatar.svg(escapedName: escape(poet.name)))
            </footer>
            """
        } else {
            footer = ""
        }
        if let draft {
            return """
            <article data-draft="\(draft.index)">
              <div role="button" tabindex="0"><span class="status">案\(draft.index + 1)を直す、</span>\(body)</div>
              <button type="button" aria-label="案\(draft.index + 1)の操作\(draft.inList ? "、使用中" : "")" class="\(draft.inList ? "current" : "")">
                <svg aria-hidden="true" width="20" height="16" viewBox="0 0 20 16">
                  <circle cx="4" cy="8" r="1.3"/><circle cx="10" cy="8" r="1.3"/><circle cx="16" cy="8" r="1.3"/>
                </svg>
              </button>
            </article>
            """
        }
        if let poemID {
            return """
            <article data-poem="\(poemID)" role="button" tabindex="0"><div>\(body)</div></article>
            """
        }
        return "<article><div>\(body)</div>\(footer)</article>"
    }
}

struct Paper: UIViewRepresentable {
    let verses: [Verse]
    @Binding var liked: Set<Int>
    let bottomInset: CGFloat
    let onReading: (Bool) -> Void

    var onOpen: ((Poem.ID) -> Void)?
    var onEditDraft: ((Int) -> Void)?
    var onDraftActions: ((Int) -> Void)?
    var previewCursor: Int?
    var onTapPaper: (() -> Void)?

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler, UIScrollViewDelegate {
        var previous: [Verse]?
        var liked = Set<Int>()
        var onOpen: ((Poem.ID) -> Void)?
        var onEditDraft: ((Int) -> Void)?
        var onDraftActions: ((Int) -> Void)?
        var loading: [Verse]?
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
        var onTapPaper: (() -> Void)?
        var previewCursor: Int?
        private var dragOriginY: CGFloat?

        func fitPreview(in web: WKWebView) {
            guard let previewCursor else { return }
            web.callAsyncJavaScript("fitPreview(cursor)", arguments: ["cursor": previewCursor], in: nil, in: .page)
        }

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
            if let value = message.body as? String, let id = UUID(uuidString: value) {
                onOpen?(id)
                return
            }
            if message.name == "showBar" {
                onTapPaper?()
                onReading?(false)
                return
            }
            if let index = message.body as? Int {
                switch message.name {
                case "editDraft": onEditDraft?(index)
                case "draftActions": onDraftActions?(index)
                case "like": onLike?(index)
                default: break
                }
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if let loading, let previous { render(previous, replacing: loading, in: webView) }
            loading = nil
            fitPreview(in: webView)
            updateLikes(in: webView)
        }

        // 紙面を読み込み直すと横送りや拡大位置が失われるため、変更した一首だけを更新する。
        func render(_ verses: [Verse], replacing old: [Verse], in web: WKWebView) {
            for (index, verse) in verses.enumerated() where verse != old[index] {
                web.callAsyncJavaScript("""
                    const articles = document.getElementsByTagName('article');
                    articles[index].outerHTML = html;
                    fitCombined(articles[index]);
                    """,
                    arguments: ["index": index, "html": verse.html], in: nil, in: .page)
            }
        }

        func updateLikes(in web: WKWebView) {
            web.callAsyncJavaScript("""
                for (const button of document.querySelectorAll('.publication button')) {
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
        if onEditDraft != nil { web.overrideUserInterfaceStyle = .light }
        web.configuration.userContentController.add(context.coordinator, name: "like")
        web.configuration.userContentController.add(context.coordinator, name: "showBar")
        web.configuration.userContentController.add(context.coordinator, name: "openPoem")
        web.configuration.userContentController.add(context.coordinator, name: "editDraft")
        web.configuration.userContentController.add(context.coordinator, name: "draftActions")
        web.navigationDelegate = context.coordinator
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.delegate = context.coordinator
        web.scrollView.showsHorizontalScrollIndicator = false
        web.isOpaque = false
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.onTapPaper = onTapPaper
        let cursorChanged = context.coordinator.previewCursor != previewCursor
        context.coordinator.previewCursor = previewCursor
        context.coordinator.onOpen = onOpen
        context.coordinator.onEditDraft = onEditDraft
        context.coordinator.onDraftActions = onDraftActions
        context.coordinator.onReading = onReading
        context.coordinator.onLike = { id in
            if !liked.insert(id).inserted { liked.remove(id) }
        }
        let likesChanged = context.coordinator.liked != liked
        context.coordinator.liked = liked
        if context.coordinator.previous == verses {
            if cursorChanged && context.coordinator.loading == nil { context.coordinator.fitPreview(in: web) }
            if likesChanged { context.coordinator.updateLikes(in: web) }
            return
        }
        let old = context.coordinator.previous
        context.coordinator.previous = verses
        if let old, old.count == verses.count {
            if context.coordinator.loading == nil {
                context.coordinator.render(verses, replacing: old, in: web)
                context.coordinator.fitPreview(in: web)
                if verses.contains(where: { $0.publication != nil }) { context.coordinator.updateLikes(in: web) }
            }
            return
        }
        context.coordinator.loading = verses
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
        article > div {
          writing-mode:vertical-rl; white-space:pre; line-height:63px;
          font-kerning:none; font-variant-east-asian:full-width;
        }
        article[data-poem] > div { cursor:pointer; -webkit-user-select:none }
        /* 案が増えても字の大きさを保ち、列の間隔だけを詰める。 */
        body:has([data-draft]) {
          width:100%; padding:27px 12px 16px; -webkit-user-select:none;
        }
        article[data-draft] { flex-shrink:1; min-height:0; -webkit-tap-highlight-color:transparent }
        [data-draft] > div {
          line-height:min(63px, (100vw - 24px) / \(Poem.draftLimit)); cursor:pointer;
        }
        [data-draft] button {
          display:grid; place-items:center; position:relative; margin-top:5px;
          width:44px; height:44px; border:0; padding:0; background:none; color:#555;
        }
        [data-draft] button:active { opacity:0.4 }
        [data-draft] button svg { fill:currentColor; stroke:none }
        [data-draft]:not(:only-child) .current::after {
          content:""; position:absolute; bottom:8px; width:20px; height:1px; background:currentColor;
        }
        [data-draft] .status { position:absolute; width:1px; height:1px; overflow:hidden; clip-path:inset(50%) }
        body.preview { padding:24px 0 16px; -webkit-user-select:none }
        .preview article { min-height:0 }
        rt { font-size:0.5em }
        .combined { text-combine-upright:all; -webkit-text-combine:horizontal }
        .compressed {
          display:inline-block; writing-mode:horizontal-tb;
          width:1em; height:1em; line-height:1; font-variant-east-asian:normal;
          text-align:center; overflow:clip;
        }
        .compressed > span { display:inline-block; transform-origin:left center }
        footer { margin-top:auto; padding-top:20px; font-size:12px }
        .publication { display:flex; flex-direction:column; align-items:center; gap:5px; padding-top:11px }
        .author { border-radius:7px }
        .publication button {
          -webkit-tap-highlight-color:transparent;
          -webkit-user-select:none; user-select:none;
          display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px;
          width:46px; height:44px; padding:0; border:0; background:none;
          font:12px/1 -apple-system,sans-serif; color:#666b70; touch-action:manipulation;
        }
        button svg { fill:none; stroke:currentColor; stroke-width:1.55; stroke-linejoin:round }
        .publication button:active svg { transform:scale(.88) }
        button[aria-pressed="true"] { color:#d45972 }
        button[aria-pressed="true"] svg { fill:currentColor }
        </style>
        <body class="\(previewCursor != nil ? "preview" : "")">
        \(verses.map(\.html).joined())
        <script>
        // WebKitの縦中横が解除され、一字分の高さを超えた場合だけ横組みを圧縮する。
        function fitCombined(root) {
            for (const item of root.querySelectorAll('.combined, .compressed')) {
                const em = parseFloat(getComputedStyle(item).fontSize);
                if (item.classList.contains('combined')) {
                    if (item.getBoundingClientRect().height <= em + 0.5) continue;
                    const text = document.createElement('span');
                    text.textContent = item.textContent;
                    item.replaceChildren(text);
                    item.className = 'compressed';
                }
                const text = item.firstElementChild;
                text.style.transform = 'scaleX(' + Math.min(1, em / text.offsetWidth) + ')';
            }
        }
        fitCombined(document);
        \(previewCursor == nil ? "" : Self.previewScript)
        document.addEventListener('click', event => {
            const handlers = window.webkit.messageHandlers;
            const poem = event.target.closest('[data-poem] > div')?.parentElement;
            const button = event.target.closest('.publication button');
            const draft = event.target.closest('[data-draft]');
            if (draft) {
                const index = Number(draft.dataset.draft);
                if (event.target.closest('button')) handlers.draftActions.postMessage(index);
                else if (event.target.closest('[data-draft] > div')) handlers.editDraft.postMessage(index);
            } else if (poem) handlers.openPoem.postMessage(poem.dataset.poem);
            else if (button) handlers.like.postMessage(Number(button.dataset.id));
            else handlers.showBar.postMessage(null);
        });
        </script>
        </body></html>
        """, baseURL: nil)
    }

    // 一行を保ったまま実際の組み上がりで縮小し、13pxでも収まらない歌は編集位置を追う。
    private static let previewScript = """
    let position = 0;
    function fitPreview(cursor) {
        position = cursor;
        const line = document.querySelector('article > div');
        // 縦書きのflex要素は縮小前の高さを保つことがあるため、文字列を直接測る。
        const text = document.createRange();
        text.selectNodeContents(line);
        const available = window.innerHeight - 40;
        line.style.fontSize = '18px';
        const natural = text.getBoundingClientRect().height;
        if (natural > available)
            line.style.fontSize = Math.max(13, 18 * available / natural) + 'px';
        fitCombined(line);
        const height = Math.ceil(text.getBoundingClientRect().height);
        line.style.height = height + 'px';
        if (height <= available) return;

        const walker = document.createTreeWalker(line, NodeFilter.SHOW_TEXT);
        while (walker.nextNode()) {
            const node = walker.currentNode;
            if (node.parentElement.closest('rt')) continue;
            if (cursor > node.length) {
                cursor -= node.length;
                continue;
            }
            const range = document.createRange();
            range.setStart(node, Math.max(0, cursor - 1));
            range.setEnd(node, Math.max(1, cursor));
            const rect = range.getBoundingClientRect();
            if (rect.top < 24 || rect.bottom > window.innerHeight - 16) {
                const center = window.scrollY + rect.top - window.innerHeight / 2;
                window.scrollTo(0, Math.max(0, Math.min(center, height - available)));
            }
            break;
        }
    }
    window.addEventListener('resize', () => fitPreview(position));
    """
}

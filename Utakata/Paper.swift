import SwiftUI
import WebKit

private extension User {
    var avatarHTML: String {
        let data = UIImage(resource: avatar).pngData()?.base64EncodedString() ?? ""
        let alt = escapeAttribute(name)
        return """
        <button data-author="\(id)" aria-label="\(alt)のプロフィール"><img class="author-avatar" src="data:image/png;base64,\(data)" width="22" height="22" alt=""></button>
        """
    }
}

func escapeHTML(_ value: String) -> String {
    value.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
}

private func escapeAttribute(_ value: String) -> String {
    escapeHTML(value).replacingOccurrences(of: "\"", with: "&quot;")
}

struct Verse: Equatable {
    let parts: [Poem.Part]
    var publication: Publication?
    var itemID: UUID?
    var isCurrent = false
    var showsAuthor = true

    var bodyHTML: String {
        parts.map { part in
            let base = part.runs.map { run in
                switch run {
                case .text(let text): escapeHTML(text)
                case .combined(let text): "<span class='combined'>\(escapeHTML(text))</span>"
                }
            }.joined()
            guard let rubyText = part.rubyText else { return base }
            return "<ruby>\(base)<rt>\(escapeHTML(rubyText))</rt></ruby>"
        }.joined()
    }

    var html: String {
        let body = bodyHTML
        let label = escapeAttribute(parts.reading)
        let footer: String
        if let publication {
            let author = publication.author
            footer = """
            <footer class="publication">
              <button type="button" aria-pressed="false" aria-label="いいね \(publication.likes)件"
                      data-id="\(publication.id)" data-count="\(publication.likes)">
                <svg aria-hidden="true" width="16" height="16" viewBox="0 0 16 16">
                  <path d="M8 14C6 12 1 9 1 5.5A3.8 3.8 0 0 1 8 3.5A3.8 3.8 0 0 1 15 5.5C15 9 10 12 8 14Z"/>
                </svg>
                <span>\(publication.likes)</span>
              </button>
              \(showsAuthor ? author.avatarHTML : "")
            </footer>
            """
            return """
            <article><div><span role="button" tabindex="0" aria-label="\(label)" id="poem-\(publication.id)" data-poem="\(publication.id)">\(body)</span></div>\(footer)</article>
            """
        } else if isCurrent {
            let flower = "M0 -7 3 -4 1.4 -1.5 4 -3 6 0 4 2 1.4 1 1.4 4H-1.4V1L-4 2 -6 0 -4 -3 -1.4 -1.5 -3 -4Z"
            footer = """
            <footer aria-hidden="true">
              <svg width="22" height="19" viewBox="0 0 48 42" fill="currentColor" opacity=".8">
                <path d="\(flower)" transform="translate(4 16) rotate(-32) scale(.64)"/>
                <path d="\(flower)" transform="translate(13 11) rotate(-14) scale(.72)"/>
                <path d="\(flower)" transform="translate(24 8) scale(.84)"/>
                <path d="\(flower)" transform="translate(35 11) rotate(14) scale(.72)"/>
                <path d="\(flower)" transform="translate(44 16) rotate(32) scale(.64)"/>
                <g fill="none" stroke="currentColor" stroke-width="2.4">
                  <path d="M4 16L10 28Q24 24 38 28L44 16
                           M5 17Q12 20 13 12Q19 19 24 10Q29 19 35 12Q36 20 43 17"/>
                  <path d="M10 28V34C10 39 38 39 38 34V28M10 34Q24 30 38 34"/>
                </g>
              </svg>
            </footer>
            """
        } else {
            footer = ""
        }
        if let itemID {
            return """
            <article data-item="\(itemID)" role="button" tabindex="0"
                     aria-label="\(isCurrent ? "採用中の案、" : "")\(label)"><div>\(body)</div>\(footer)</article>
            """
        }
        return """
        <article><div role="text" aria-label="\(label)">\(body)</div></article>
        """
    }
}

struct Paper: UIViewRepresentable {
    let verses: [Verse]
    @Binding var liked: Set<Int>
    let onReading: (Bool) -> Void

    struct Title {
        let text: String
        var edit: (() -> Void)? = nil

        var isBook = false
        var authorName: String?

        var html: String {
            let title = headingHTML(actionDescription: edit == nil ? nil : "編集する")
            guard let authorName else { return title }
            return "<header>\(title)<div class='author-name'>\(escapeHTML(authorName))</div></header>"
        }

        func headingHTML(actionDescription: String? = nil) -> String {
            let escaped = escapeHTML(text)
            let style = isBook ? " class='book'" : ""
            let heading = actionDescription.map { "<button aria-description='\($0)'>\(escaped)</button>" } ?? escaped
            return "<h1\(style) style='--length:\(max(1, text.count))'>\(heading)</h1>"
        }
    }

    var single = false
    var onOpenPoem: ((Int) -> Void)?
    var onOpenAuthor: ((User) -> Void)?
    var title: Title?
    var start: PoemLocation?
    var bookHTML: String?
    var navigation: BookNavigation?
    var onOpenSequence: ((UUID) -> Void)?
    var selectedPoemID: Poem.ID?
    var onOpenItem: ((UUID) -> Void)?
    var previewCursor: Int?
    var onPreviewInteraction: (() -> Void)?

    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler, UIScrollViewDelegate {
        var title: Title?
        var detailHTML: String?
        var pendingDetailHTML: String?
        var onOpenSequence: ((UUID) -> Void)?
        var previous: [Verse]?
        var liked = Set<Int>()
        var onOpenItem: ((UUID) -> Void)?
        var loading: [Verse]?
        var onOpenPoem: ((Int) -> Void)?
        var onOpenAuthor: ((User) -> Void)?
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
        var onPreviewInteraction: (() -> Void)?
        var previewCursor: Int?
        private var dragOriginY: CGFloat?

        func revealCursor(in web: WKWebView) {
            guard let previewCursor else { return }
            web.callAsyncJavaScript("revealCursor(cursor)", arguments: ["cursor": previewCursor], in: nil, in: .page)
        }

        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            scrollLock = nil
            onPreviewInteraction?()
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
                if message.name == "openSequence" { onOpenSequence?(id) }
                else { onOpenItem?(id) }
                return
            }
            if message.name == "editTitle" {
                title?.edit?()
                return
            }
            if message.name == "showBar" {
                onPreviewInteraction?()
                onReading?(false)
                return
            }
            if let id = message.body as? Int {
                switch message.name {
                case "openPoem": onOpenPoem?(id)
                case "openAuthor":
                    if let author = previous?.compactMap(\.publication?.author).first(where: { $0.id == id }) {
                        onOpenAuthor?(author)
                    }
                case "like": onLike?(id)
                default: break
                }
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            if let pendingDetailHTML {
                replaceDetail(pendingDetailHTML, in: webView)
                self.pendingDetailHTML = nil
            } else if let loading, let previous, loading != previous {
                if loading.contains(where: { $0.publication != nil }) {
                    replaceFeed(previous, in: webView)
                } else {
                    render(previous, replacing: loading, in: webView)
                }
            }
            loading = nil
            revealCursor(in: webView)
            updateLikes(in: webView)
        }

        func replaceDetail(_ html: String, in web: WKWebView) {
            web.callAsyncJavaScript("replaceDetail(html, scale)",
                                    arguments: ["html": html, "scale": web.scrollView.zoomScale],
                                    in: nil, in: .page)
        }

        // 紙面を読み込み直さず、変更された箇所を新しい順序と内容に揃える。
        func render(_ verses: [Verse], replacing old: [Verse], in web: WKWebView, scrollTo index: Int? = nil) {
            let changes = verses.enumerated().compactMap { index, verse -> [String: Any]? in
                guard verse != old[index] else { return nil }
                return ["index": index, "html": verse.html]
            }
            web.callAsyncJavaScript("""
                const articles = document.getElementsByTagName('article');
                for (const change of changes) {
                    articles[change.index].outerHTML = change.html;
                    fitCombined(articles[change.index]);
                }
                if (index >= 0) articles[index].scrollIntoView({block: 'start', inline: 'center'});
                """, arguments: ["changes": changes, "index": index ?? -1], in: nil, in: .page)
        }

        // フォロー変更前に開いた一首（未操作なら右端の一首）を基準に、残った歌を同じ位置に置く。
        func replaceFeed(_ verses: [Verse], in web: WKWebView) {
            web.callAsyncJavaScript("""
                const poems = [...document.querySelectorAll('[data-poem]')];
                const edge = visualViewport.offsetLeft + visualViewport.width;
                const current = tapped ?? poems.find(p => p.getBoundingClientRect().left < edge) ?? poems[0];
                const index = poems.indexOf(current);
                const order = poems.slice(index).concat(poems.slice(0, index).reverse());
                const right = current.getBoundingClientRect().right;
                const y = window.scrollY;
                document.querySelector('meta[name=viewport]').content = 'width=device-width,initial-scale=' + scale;
                document.body.innerHTML = html;
                fitCombined(document);
                tapped = null;
                for (const poem of order) {
                    const target = document.getElementById(poem.id);
                    if (!target) continue;
                    window.scrollTo(window.scrollX + target.getBoundingClientRect().right - right, y);
                    break;
                }
                """, arguments: ["html": verses.map(\.html).joined(), "scale": web.scrollView.zoomScale],
                in: nil, in: .page)
        }

        func updateLikes(in web: WKWebView) {
            web.callAsyncJavaScript("""
                for (const button of document.querySelectorAll('.publication button[data-id]')) {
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
        web.configuration.userContentController.add(context.coordinator, name: "openAuthor")
        navigation?.web = web
        web.configuration.userContentController.add(context.coordinator, name: "like")
        web.configuration.userContentController.add(context.coordinator, name: "showBar")
        web.configuration.userContentController.add(context.coordinator, name: "openItem")
        web.configuration.userContentController.add(context.coordinator, name: "editTitle")
        web.configuration.userContentController.add(context.coordinator, name: "openSequence")
        web.configuration.userContentController.add(context.coordinator, name: "openPoem")
        web.navigationDelegate = context.coordinator
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.delegate = context.coordinator
        web.scrollView.showsHorizontalScrollIndicator = false
        web.isOpaque = false
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        context.coordinator.onPreviewInteraction = onPreviewInteraction
        let cursorChanged = context.coordinator.previewCursor != previewCursor
        context.coordinator.previewCursor = previewCursor
        context.coordinator.onOpenAuthor = onOpenAuthor
        context.coordinator.onOpenPoem = onOpenPoem
        context.coordinator.onOpenItem = onOpenItem
        context.coordinator.onReading = onReading
        context.coordinator.onLike = { id in
            if !liked.insert(id).inserted { liked.remove(id) }
        }
        let likesChanged = context.coordinator.liked != liked
        context.coordinator.liked = liked
        context.coordinator.title = title
        context.coordinator.onOpenSequence = onOpenSequence
        if let title {
            let html = title.html + (bookHTML ?? verses.map(\.html).joined())
            let previous = context.coordinator.detailHTML
            context.coordinator.detailHTML = html
            if let previous {
                guard previous != html else { return }
                if context.coordinator.loading == nil {
                    context.coordinator.replaceDetail(html, in: web)
                } else {
                    context.coordinator.pendingDetailHTML = html
                }
                return
            }
        } else if context.coordinator.previous == verses {
            if cursorChanged && context.coordinator.loading == nil { context.coordinator.revealCursor(in: web) }
            if likesChanged { context.coordinator.updateLikes(in: web) }
            return
        }
        let old = context.coordinator.previous
        context.coordinator.previous = verses
        if let old, old.contains(where: { $0.publication != nil }) {
            if context.coordinator.loading == nil {
                context.coordinator.replaceFeed(verses, in: web)
                context.coordinator.updateLikes(in: web)
            }
            return
        }
        if let old, old.count == verses.count {
            if context.coordinator.loading == nil {
                // 一覧から開いた短歌の位置が変わっても、復帰時に同じ一首を読めるようにする。
                let scrollTo: Int?
                if let selectedPoemID,
                   let from = old.firstIndex(where: { $0.itemID == selectedPoemID }),
                   let to = verses.firstIndex(where: { $0.itemID == selectedPoemID }),
                   from != to {
                    scrollTo = to
                } else {
                    scrollTo = nil
                }
                context.coordinator.render(verses, replacing: old, in: web, scrollTo: scrollTo)
                context.coordinator.revealCursor(in: web)
                if verses.contains(where: { $0.publication != nil }) { context.coordinator.updateLikes(in: web) }
            }
            return
        }
        // 新しい案は紙面の左端に追加し、画面幅を超えても保存した案を見せる。
        if let old, !old.isEmpty, context.coordinator.loading == nil, verses.count == old.count + 1,
           verses.dropLast().elementsEqual(old), let added = verses.last, added.itemID != nil {
            web.callAsyncJavaScript("""
                const last = document.querySelector('article:last-of-type');
                last.insertAdjacentHTML('afterend', html);
                fitCombined(last.nextElementSibling);
                last.nextElementSibling.scrollIntoView({block: 'start', inline: 'nearest'});
                """, arguments: ["html": added.html], in: nil, in: .page)
            return
        }
        // 削除時も同じ紙面を保ち、端の一首を消した場合は隣の歌を表示する。
        if let old, context.coordinator.loading == nil, old.count == verses.count + 1,
           let index = old.indices.first(where: { $0 == verses.count || old[$0] != verses[$0] }),
           let removed = old[index].itemID,
           old.filter({ $0.itemID != removed }) == verses {
            web.callAsyncJavaScript("""
                // 紙面の幅が変わるとWebKitが初期倍率に戻すことがある。
                document.querySelector('meta[name=viewport]').content = 'width=device-width,initial-scale=' + scale;
                const poem = document.querySelector('[data-item="' + id + '"]');
                const neighbor = poem.nextElementSibling ?? poem.previousElementSibling;
                poem.remove();
                neighbor?.scrollIntoView({block: 'nearest', inline: 'nearest'});
                """, arguments: ["id": removed.uuidString, "scale": web.scrollView.zoomScale],
                in: nil, in: .page)
            return
        }
        context.coordinator.loading = verses
        let content = context.coordinator.detailHTML ?? verses.map(\.html).joined()
        let mode = single ? "single" : previewCursor != nil ? "preview" : ""
        web.loadHTMLString("""
        <!doctype html>
        <html lang="ja" dir="rtl">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <style>
        :root { color-scheme:light dark; font:-apple-system-body; -webkit-text-size-adjust:100% }
        body {
          margin:0; display:flex; width:max-content; min-width:100%;
          justify-content:center; align-items:flex-start; box-sizing:border-box; padding:27px 13.5px calc(23px + \(ControlLayout.barHeight)px) 45px;
          font:calc(1rem * \(Typography.textSize) / 17) "Hiragino Mincho ProN",serif; color:#191919;
        }
        @media (prefers-color-scheme: dark) { body { color:#efefed } }
        body:has(h1) { justify-content:flex-start }
        /* タイトルは一行を保ち、字間、文字サイズの順に詰める。下限を超える長さは縦に読む。 */
        h1 {
          --size:\(Typography.sequenceTitleSize)px; --minimum:19px; --spacing:.08em;
          --available:calc(100svh - 66px - \(ControlLayout.barHeight)px);
          --pitch:calc((var(--available) - var(--signature, 0px)) / var(--length));
          direction:ltr; writing-mode:vertical-rl; white-space:pre; margin:16px 0 0; flex:none;
          font-size:clamp(var(--minimum), var(--pitch), var(--size));
          font-weight:normal; line-height:1.65;
          letter-spacing:clamp(0px, var(--pitch) - var(--size), var(--spacing));
        }
        h1.book { --size:\(Typography.bookTitleSize)px; --minimum:20px; --spacing:.14em }
        header {
          display:grid; justify-items:center; flex:none;
          --gap:40px; gap:var(--gap); margin:16px 16px 0 42px;
        }
        header h1 { --signature:calc(var(--author-name-height) + var(--gap)); margin:0 }
        header .author-name {
          direction:ltr; writing-mode:vertical-rl; white-space:pre;
          font-size:1rem; letter-spacing:.1em; line-height:1.7;
        }
        h1 button { all:unset; cursor:pointer; -webkit-user-select:none; -webkit-tap-highlight-color:transparent }
        button:focus-visible, [role=button]:focus-visible { outline:2px solid currentColor; outline-offset:2px }
        body > h1.book { margin-right:24px }
        header:has(.book) { margin:16px 30px 0 0; --gap:56px }
        header .book + .author-name { font-size:19px }
        section { display:flex; align-items:flex-start; flex:none; margin-right:96px }
        section h1 { line-height:max(63px, 2em) }
        .prose {
          direction:ltr; writing-mode:vertical-rl; white-space:pre-wrap; line-break:strict;
          overflow-wrap:anywhere; height:calc(100svh - 92px - \(ControlLayout.barHeight)px);
          margin-top:20px; font-size:1rem; line-height:2; letter-spacing:.035em;
        }
        article {
          direction:ltr; display:flex; flex-direction:column;
          align-items:center; flex:0 0 max(63px, 2em); min-width:0; min-height:calc(100svh - 50px - \(ControlLayout.barHeight)px);
        }
        article > div {
          writing-mode:vertical-rl; white-space:pre; line-height:max(63px, 2em);
          font-kerning:none; font-variant-east-asian:full-width;
        }
        article[data-item] { -webkit-tap-highlight-color:transparent }
        article[data-item] > div, article[data-item] > footer { cursor:pointer; -webkit-user-select:none }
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
        [data-poem] { cursor:pointer; -webkit-user-select:none; -webkit-tap-highlight-color:transparent }
        body.single { width:100%; padding-inline:28px }
        .single article { flex:1 }
        .author-avatar { border-radius:7px }
        .publication button[data-author] { margin-top:-5px; margin-bottom:-11px }
        .publication button {
          -webkit-tap-highlight-color:transparent;
          -webkit-user-select:none; user-select:none;
          display:flex; flex-direction:column; align-items:center; justify-content:center; gap:4px;
          width:46px; height:\(ControlLayout.target)px; padding:0; border:0; background:none;
          font:clamp(12px, .71rem, 17px)/1 -apple-system,sans-serif; color:light-dark(#666b70, #b3b3b3); touch-action:manipulation;
        }
        button svg { fill:none; stroke:currentColor; stroke-width:1.55; stroke-linejoin:round }
        [data-poem]:active, h1 button:active,
        article[data-item]:has(> div:active, > footer:active),
        .publication button:active { opacity:\(ControlLayout.pressedOpacity) }
        button[aria-pressed="true"] { color:light-dark(#b03755, #ff95aa) }
        button[aria-pressed="true"] svg { fill:currentColor }
        </style>
        <body class="\(mode)">
        \(content)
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
        function layoutPaper() {
            const authorName = document.querySelector('header .author-name');
            if (authorName) {
                authorName.parentElement.style.setProperty('--author-name-height', authorName.getBoundingClientRect().height + 'px');
            }
            fitCombined(document);
        }
        layoutPaper();
        \(title == nil ? "" : Self.detailScript)
        \(start?.initialScrollScript ?? "")
        \(previewCursor == nil ? "" : Self.previewScript)
        // iOSのWebKitでタッチによる :active を有効にする。
        document.addEventListener('touchstart', () => {}, {passive:true});
        // role=button の一首も通常のボタンと同じ経路で開く。
        document.addEventListener('keydown', event => {
            if (!event.target.matches('[role=button]') || event.altKey || event.ctrlKey || event.metaKey) return;
            if (event.key !== 'Enter' && event.key !== ' ') return;
            event.preventDefault();
            if (!event.repeat) event.target.click();
        });
        let tapped;
        window.addEventListener('scroll', () => tapped = null);
        document.addEventListener('click', event => {
            const handlers = window.webkit.messageHandlers;
            const item = event.target.closest('[data-item]');
            const button = event.target.closest('.publication button');
            const poem = event.target.closest('[data-poem]');
            const heading = event.target.closest('section h1 button');
            if (poem || button?.hasAttribute("data-author")) {
                tapped = event.target.closest('article').querySelector('[data-poem]');
            }
            if (heading) handlers.openSequence.postMessage(heading.closest('section').id);
            else if (item && (item !== event.target || event.detail === 0)) handlers.openItem.postMessage(item.dataset.item);
            else if (event.target.closest('h1 button')) handlers.editTitle.postMessage(null);
            else if (poem) handlers.openPoem.postMessage(Number(poem.dataset.poem));
            else if (button?.hasAttribute("data-author")) handlers.openAuthor.postMessage(Number(button.dataset.author));
            else if (button) handlers.like.postMessage(Number(button.dataset.id));
            else handlers.showBar.postMessage(null);
        });
        </script>
        </body></html>
        """, baseURL: nil)
    }

    private static let detailScript = """
    // 連作内の一首と、歌集内のその連作を組にして追う。
    let opened;
    let openedX;
    function remember(poem) {
        opened = poem;
        openedX = window.scrollX;
    }
    document.addEventListener('click', event => {
        const target = event.target.closest('[data-item], section h1:has(button)');
        if (target) remember(target);
    });
    // 初期位置への移動では、端で中央に寄せきれない一首もそのまま追う。
    window.addEventListener('scroll', () => {
        if (opened && window.scrollX !== openedX) opened = null;
    });

    function currentSection() {
        if (opened) return opened.closest('section');
        if (window.scrollX >= 0) return;
        const page = document.scrollingElement;
        if (window.scrollX <= page.clientWidth - page.scrollWidth + 1) {
            return document.querySelector('section:last-of-type');
        }
        const line = window.innerWidth * .72;
        let current;
        for (const section of document.querySelectorAll('section')) {
            if (section.getBoundingClientRect().right < line) break;
            current = section;
        }
        return current;
    }

    function goToSection(id) {
        opened = null;
        const section = document.getElementById(id);
        const x = section ? window.scrollX + section.getBoundingClientRect().right - window.innerWidth + 24 : 0;
        window.scrollTo(x, 0);
        const target = section?.firstElementChild ?? document.querySelector('h1');
        const focus = target.querySelector('button') ?? target;
        if (focus === target) focus.tabIndex = -1;
        focus.focus({preventScroll: true});
        // 終端付近で先頭を右端に寄せきれない場合も、選んだ項目を記憶する。
        if (section) remember(section);
    }

    function neighbors(order, id) {
        const index = order.indexOf(id);
        return order.slice(index + 1).concat(order.slice(0, index).reverse());
    }

    function replaceDetail(html, scale) {
        const book = !!document.querySelector('h1.book');
        const sections = Array.from(document.querySelectorAll('section'));
        const center = visualViewport.offsetLeft + visualViewport.width / 2;
        // タップした一首を優先し、紙面から直接編集したときは中央の行を追う。
        const line = document.elementFromPoint(center, visualViewport.offsetTop + 40);
        const poem = opened ?? (window.scrollX < 0 ? line?.closest('article') : null);
        const section = poem?.closest('section') ?? currentSection();
        const source = book ? section : document.body;
        const order = Array.from(source?.querySelectorAll('article') ?? [], node => node.dataset.item);
        const offset = (poem ?? source)?.getBoundingClientRect().right;
        const y = window.scrollY;
        document.querySelector('meta[name=viewport]').content = 'width=device-width,initial-scale=' + scale;
        const template = document.createElement('template');
        template.innerHTML = html;
        document.body.replaceChildren(template.content);
        layoutPaper();
        opened = null;
        if (book && !section) return goToSection('');
        const entry = book ? document.getElementById(section.id) : document.body;
        if (!entry) {
            const ids = neighbors(sections.map(node => node.id), section.id);
            return goToSection(ids.find(id => document.getElementById(id)) ?? '');
        }
        if (poem?.dataset.item) {
            const id = poem.dataset.item;
            const remaining = new Map(Array.from(entry.querySelectorAll('article'), node => [node.dataset.item, node]));
            const target = remaining.get(id) ?? remaining.get(neighbors(order, id).find(key => remaining.has(key)));
            if (!target) return goToSection(entry.id);
            window.scrollTo(window.scrollX + target.getBoundingClientRect().right - offset, y);
            remember(target);
            return;
        }
        // 長文の途中では見出しからの距離を保ち、短縮された場合だけ末尾に寄せる。
        const rect = entry.getBoundingClientRect();
        const right = Math.min(offset, rect.width + window.innerWidth * .72 - 20);
        window.scrollTo(window.scrollX + rect.right - right, y);
    }
    """

    private static let previewScript = """
    let position = 0;
    function revealCursor(cursor) {
        position = cursor;
        const line = document.querySelector('article > div');
        if (document.documentElement.scrollHeight <= window.innerHeight) return;

        const walker = document.createTreeWalker(line, NodeFilter.SHOW_TEXT);
        while (walker.nextNode()) {
            const node = walker.currentNode;
            if (node.parentElement.closest('rt')) continue;
            if (cursor > node.length) {
                cursor -= node.length;
                continue;
            }
            // 縦中横の途中でも、圧縮前の文字位置ではなく一字分の枠を追う。
            const combined = node.parentElement.closest('.combined, .compressed');
            let rect;
            if (combined) {
                rect = combined.getBoundingClientRect();
            } else {
                const range = document.createRange();
                range.setStart(node, Math.max(0, cursor - 1));
                range.setEnd(node, Math.max(1, cursor));
                rect = range.getBoundingClientRect();
            }
            if (rect.top < 24 || rect.bottom > window.innerHeight - 16) {
                const center = window.scrollY + rect.top - window.innerHeight / 2;
                window.scrollTo(0, center);
            }
            break;
        }
    }
    window.addEventListener('resize', () => revealCursor(position));
    """
}

private extension PoemLocation {
    // 初回の組版中にだけ位置を合わせ、両端の余白は既存のスクロール範囲に収める。
    var initialScrollScript: String {
        let root = sequenceID.map { "document.getElementById('\($0)')" } ?? "document"
        return """
        const initial = \(root)?.querySelector('[data-item="\(poemID)"]');
        if (initial) {
            const rect = initial.getBoundingClientRect();
            window.scrollTo(window.scrollX + rect.left + rect.width / 2 - window.innerWidth / 2, 0);
            remember(initial);
        }
        """
    }
}

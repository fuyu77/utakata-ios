import SwiftUI
import WebKit

enum AuthorDisplay: String, CaseIterable {
    case image = "画像のみ", name = "名前のみ", both = "画像と名前", hidden = "非表示"
}

struct Poet: Equatable {
    let name: String
    let avatar: Avatar

    enum Avatar {
        case sea, hills, sunset, flower, moon, leaf

        var svg: String {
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
            <svg aria-hidden="true" viewBox="0 0 22 22" width="22" height="22">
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
    let poet: Poet?

    init(parts: [Part], caption: String? = nil, poet: Poet? = nil) {
        self.parts = parts
        self.caption = caption
        self.poet = poet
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
        if let poet {
            footer = """
            <footer class="author">\(poet.avatar.svg)<span>\(escape(poet.name))</span></footer>
            """
        } else {
            footer = caption.map { "<footer>\(escape($0))</footer>" } ?? ""
        }
        return "<article><div>\(body)</div>\(footer)</article>"
    }
}

struct Paper: UIViewRepresentable {
    let verses: [Verse]

    let authorDisplay: AuthorDisplay

    class Coordinator: NSObject, WKNavigationDelegate {
        var previous: [Verse]?
        var display: AuthorDisplay?

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            applyDisplay(to: webView)
        }

        func applyDisplay(to web: WKWebView) {
            guard let display else { return }
            web.callAsyncJavaScript("document.body.dataset.author = mode",
                                    arguments: ["mode": display.rawValue], in: nil, in: .page)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView()
        web.navigationDelegate = context.coordinator
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.isDirectionalLockEnabled = true
        web.scrollView.showsHorizontalScrollIndicator = false
        web.isOpaque = false
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        let changed = context.coordinator.display != authorDisplay
        context.coordinator.display = authorDisplay
        if context.coordinator.previous == verses {
            // 作者表示だけの変更では、読みかけの位置を保つ。
            if changed { context.coordinator.applyDisplay(to: web) }
            return
        }
        context.coordinator.previous = verses
        web.loadHTMLString("""
        <!doctype html>
        <html lang="ja" dir="rtl">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <style>
        :root { color-scheme:light dark; -webkit-text-size-adjust:100% }
        body {
          margin:0; display:flex; width:max-content; min-width:100%;
          justify-content:center; align-items:flex-start; box-sizing:border-box; padding:27px 13.5px 23px;
          font:18px "Hiragino Mincho ProN",serif; color:#191919;
        }
        @media (prefers-color-scheme: dark) { body { color:#efefed } }
        article {
          direction:ltr; display:flex; flex-direction:column;
          align-items:center; flex:0 0 63px; min-width:0; min-height:calc(100svh - 50px);
        }
        article div {
          writing-mode:vertical-rl; white-space:pre; line-height:63px;
          font-kerning:none; font-variant-east-asian:full-width;
        }
        rt { font-size:9px }
        article div span { text-combine-upright:all; -webkit-text-combine:horizontal }
        footer { margin-top:auto; padding-top:20px; font-size:12px }
        footer:not(.author), .author span { opacity:.72 }
        .author { display:flex; flex-direction:column; align-items:center; gap:5px }
        .author svg { border-radius:7px }
        [data-author="\(AuthorDisplay.hidden.rawValue)"] .author,
        [data-author="\(AuthorDisplay.name.rawValue)"] .author svg { display:none }
        [data-author="\(AuthorDisplay.image.rawValue)"] .author span {
          position:absolute; width:1px; height:1px; overflow:hidden; clip-path:inset(50%);
        }
        </style>
        <body data-author="\(authorDisplay.rawValue)">\(verses.map(\.html).joined())</body></html>
        """, baseURL: nil)
    }
}

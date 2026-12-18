import SwiftUI
import WebKit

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

    init(parts: [Part], caption: String? = nil) {
        self.parts = parts
        self.caption = caption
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
        let footer = caption.map { "<footer>\(escape($0))</footer>" } ?? ""
        return "<article><div>\(body)</div>\(footer)</article>"
    }
}

struct Paper: UIViewRepresentable {
    let verses: [Verse]

    class Coordinator {
        var previous: [Verse]?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView()
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.isDirectionalLockEnabled = true
        web.scrollView.showsHorizontalScrollIndicator = false
        web.isOpaque = false
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        guard context.coordinator.previous != verses else { return }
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
        article span { text-combine-upright:all; -webkit-text-combine:horizontal }
        footer { margin-top:auto; padding-top:20px; font-size:12px; opacity:.72 }
        </style>
        <body>\(verses.map(\.html).joined())</body></html>
        """, baseURL: nil)
    }
}

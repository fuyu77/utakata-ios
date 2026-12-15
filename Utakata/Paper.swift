import SwiftUI
import WebKit

struct Verse: Equatable {
    let text: String
    let caption: String

    var html: String {
        func escape(_ value: String) -> String {
            value.replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: ">", with: "&gt;")
        }
        return "<article><div>\(escape(text))</div><footer>\(escape(caption))</footer></article>"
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
          justify-content:center; box-sizing:border-box; padding:22px 13.5px 16px;
          font:18px "Hiragino Mincho ProN",serif; color:#191919;
        }
        @media (prefers-color-scheme: dark) { body { color:#efefed } }
        article {
          direction:ltr; display:flex; flex-direction:column;
          align-items:center; width:63px; min-height:calc(100svh - 38px);
        }
        article div {
          writing-mode:vertical-rl; white-space:pre; line-height:63px;
          font-kerning:none; font-variant-east-asian:full-width;
        }
        footer { margin-top:auto; padding-top:20px; font-size:12px; opacity:.72 }
        </style>
        <body>\(verses.map(\.html).joined())</body></html>
        """, baseURL: nil)
    }
}

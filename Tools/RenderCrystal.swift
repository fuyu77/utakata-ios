// プロジェクト直下で実行する。
// swiftc -O Tools/RenderCrystal.swift -o /tmp/render-crystal && /tmp/render-crystal
import Foundation
import simd
import CoreGraphics
import ImageIO

typealias V = SIMD3<Double>
let white = V(repeating: 1)
let air = 1.0
let glass = 1.52

func smoothstep(_ low: Double, _ high: Double, _ x: Double) -> Double {
    let t = min(1, max(0, (x - low) / (high - low)))
    return t * t * (3 - 2 * t)
}

struct Plane {
    let n: V
    let distance: Double
}

// 白い撮影台を囲む明暗のパネル。斜面には黒い旗と細い光源が映る。
func studio(_ p: V, _ d: V) -> V {
    let u = d.x + p.x / 130
    let v = d.y + p.y / 110
    if d.z > 0.7 { return white * (0.64 - v * 0.28) }
    let stripe = sin(4.5 * u + 3 * v + 8 * d.z)
    let flag = smoothstep(-0.76, -0.46, stripe)
    let light = 0.025 + flag * (0.32 + stripe * 0.24) + 1.6 * smoothstep(0.78, 0.97, stripe)
    return V(0.95, 0.98, 1) * light
}

struct Crystal {
    let half: V
    let planes: [Plane]
    let thick: Bool

    init(width: Double, thick: Bool) {
        self.thick = thick
        let h = V(width / 2, 18, thick ? 5.4 : 1.8)
        half = h
        let cut = thick ? 1.15 : 0.76
        var faces = [Plane]()
        // 6面と12本の稜線の面取りを半空間の交差で定義する。
        for x in -1...1 {
            for y in -1...1 {
                for z in -1...1 {
                    let count = abs(x) + abs(y) + abs(z)
                    guard count == 1 || count == 2 else { continue }
                    let n = normalize(V(Double(x), Double(y), Double(z)))
                    let bevel = count == 1 ? 0 : (z == 0 ? cut * 0.38 : cut)
                    faces.append(Plane(n: n, distance: dot(abs(n), h) - bevel / sqrt(2)))
                }
            }
        }
        planes = faces
    }

    func background(_ p: V, _ d: V) -> V {
        if d.z > -0.62 { return studio(p, d) }
        let floor = p - d * ((p.z + half.z) / d.z)
        let offset = floor - V(0.8, thick ? 1.4 : 0.6, 0)
        let dx = abs(offset.x) - half.x, dy = abs(offset.y) - half.y
        let delta = min(0, max(dx, dy)) + hypot(max(0, dx), max(0, dy))
        let shadow = (thick ? 0.23 : 0.15) * exp(-abs(delta) / (delta < 0 ? 0.65 : (thick ? 2.6 : 1.5)))
        return white * (1 - shadow)
    }

    func trace(_ p: V, _ d: V, inside: Bool, depth: Int = 0) -> V {
        if depth >= 10 { return white * 0.38 }
        var near = 0.0, far = Double.infinity
        var normal = V.zero
        for face in planes {
            let speed = dot(face.n, d)
            let gap = face.distance - dot(face.n, p)
            if abs(speed) < 1e-10 {
                if gap < 0 { return background(p, d) }
                continue
            }
            let t = gap / speed
            if speed < 0 && t > near {
                near = t
                if !inside { normal = face.n }
            } else if speed > 0 && t < far {
                far = t
                if inside { normal = -face.n }
            }
            if near >= far { return background(p, d) }
        }
        let t = inside ? far : near
        let hit = p + t * d
        let ratio = inside ? glass / air : air / glass
        let cosine = -dot(d, normal)
        let k = 1 - ratio * ratio * (1 - cosine * cosine)
        let reflected = reflect(d, n: normal)
        let bounce = inside ? trace(hit + reflected * 0.00001, reflected, inside: true, depth: depth + 1)
                            : background(hit, reflected)
        // スネルの法則とフレネル反射率。臨界角を超えた光は内部で全反射する。
        var color = bounce
        if k > 0 {
            let c = sqrt(k)
            let s = (ratio * cosine - c) / (ratio * cosine + c)
            let r = (cosine - ratio * c) / (cosine + ratio * c)
            let fresnel = (s * s + r * r) / 2
            let transmitted = ratio * d + (ratio * cosine - c) * normal
            let through = inside ? background(hit, transmitted)
                : trace(hit + transmitted * 0.00001, transmitted, inside: true, depth: depth + 1)
            color = bounce * fresnel + through * (1 - fresnel)
        }
        if inside {
            color *= V(exp(-0.004 * t), exp(-0.0026 * t), exp(-0.002 * t))
        }
        return color
    }

    func render(name: String) throws {
        let scale = 3
        let w = (Int(half.x) * 2 + 16) * scale, h = 52 * scale
        let camera = V(20, 95, 265)
        var pixels = [UInt8]()
        for y in 0..<h {
            for x in 0..<w {
                var rgb = V.zero
                for j in 0..<3 {
                    for i in 0..<3 {
                        let u = Double(x - w / 2) + (Double(i) + 0.5) / 3
                        let v = Double(y - h / 2) + (Double(j) + 0.5) / 3
                        let target = V(u, v, 0) / Double(scale)
                        rgb += trace(camera, normalize(target - camera), inside: false)
                    }
                }
                for channel in 0..<3 {
                    pixels.append(UInt8(255 * pow(min(1, rgb[channel] / 9), 1 / 2.2) + 0.5))
                }
            }
        }
        let image = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 24, bytesPerRow: 3 * w,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: [],
                            provider: CGDataProvider(data: Data(pixels) as CFData)!, decode: nil,
                            shouldInterpolate: true, intent: .defaultIntent)!
        let folder = URL(fileURLWithPath: "Utakata/Assets.xcassets/\(name).imageset")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("glass.png")
        let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(dest, image, nil)
        precondition(CGImageDestinationFinalize(dest))
        try """
        {
          "images": [{ "filename": "glass.png", "idiom": "universal", "scale": "3x" }],
          "info": { "author": "xcode", "version": 1 }
        }
        """.write(to: folder.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
    }
}

for thick in [true, false] {
    for width in [72, 92, 134] {
        try Crystal(width: Double(width), thick: thick).render(name: (thick ? "Block" : "Plate") + String(width))
    }
}

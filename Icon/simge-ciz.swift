// Uyanik uygulama simgesini çizer: swift Icon/simge-ciz.swift Icon/Uyanik-1024.png
// Fincan ve arkasında kayık bir kopyası: "uyanık" + "kopyala".

import AppKit

let boyut: CGFloat = 1024
let cikti = CommandLine.arguments.dropFirst().first ?? "Uyanik-1024.png"

func renk(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xff) / 255,
            green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: a)
}

/// Fincan gövdesi: üstü düz, altı yuvarlak. (x, y) sol üst köşe, y aşağı doğru.
func fincan(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat) -> CGPath {
    let r = w * 0.36
    let p = CGMutablePath()
    p.move(to: CGPoint(x: x, y: y))
    p.addLine(to: CGPoint(x: x + w, y: y))
    p.addLine(to: CGPoint(x: x + w, y: y + h - r))
    p.addArc(tangent1End: CGPoint(x: x + w, y: y + h), tangent2End: CGPoint(x: x + w - r, y: y + h), radius: r)
    p.addLine(to: CGPoint(x: x + r, y: y + h))
    p.addArc(tangent1End: CGPoint(x: x, y: y + h), tangent2End: CGPoint(x: x, y: y + h - r), radius: r)
    p.closeSubpath()
    return p
}

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(boyut), height: Int(boyut), bitsPerComponent: 8,
                    bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
// Koordinatları üstten aşağı çevir.
ctx.translateBy(x: 0, y: boyut)
ctx.scaleBy(x: 1, y: -1)

// macOS simge ızgarası: 1024 tuvalde 824'lük yuvarlak kare, gölge payı.
let kare = CGRect(x: 100, y: 92, width: 824, height: 824)
let kareYol = CGPath(roundedRect: kare, cornerWidth: 185, cornerHeight: 185, transform: nil)

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 28, color: renk(0x000000, 0.28))
ctx.addPath(kareYol)
ctx.setFillColor(renk(0xFAEEDA))
ctx.fillPath()
ctx.restoreGState()

// Arka plan: sıcak krem degrade.
ctx.saveGState()
ctx.addPath(kareYol)
ctx.clip()
let degrade = CGGradient(colorsSpace: cs, colors: [renk(0xFFF6E8), renk(0xF6DDB4)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(degrade, start: CGPoint(x: 512, y: kare.minY), end: CGPoint(x: 512, y: kare.maxY), options: [])

// Fincan grubunu yuvarlak karenin ortasına al.
ctx.translateBy(x: -58, y: 10)

let cizgi: CGFloat = 26
ctx.setLineCap(.round)
ctx.setLineJoin(.round)

// Arkadaki kopya: kayık, yalnız çerçeve.
let kopya = fincan(x: 268, y: 418, w: 380, h: 300)
ctx.addPath(kopya)
ctx.setStrokeColor(renk(0xEF9F27, 0.85))
ctx.setLineWidth(cizgi)
ctx.strokePath()

// Öndeki fincan: dolu kahverengi.
let onX: CGFloat = 368, onY: CGFloat = 350, onW: CGFloat = 380, onH: CGFloat = 300
// Kulp
let kulp = CGMutablePath()
kulp.move(to: CGPoint(x: onX + onW - 10, y: onY + 60))
kulp.addLine(to: CGPoint(x: onX + onW + 40, y: onY + 60))
kulp.addArc(center: CGPoint(x: onX + onW + 40, y: onY + 130), radius: 70, startAngle: -.pi / 2, endAngle: .pi / 2, clockwise: false)
kulp.addLine(to: CGPoint(x: onX + onW - 10, y: onY + 200))
ctx.addPath(kulp)
ctx.setStrokeColor(renk(0xA8650F))
ctx.setLineWidth(34)
ctx.strokePath()

let on = fincan(x: onX, y: onY, w: onW, h: onH)
ctx.saveGState()
ctx.addPath(on)
ctx.clip()
let kahve = CGGradient(colorsSpace: cs, colors: [renk(0xC27D1E), renk(0x8E520C)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(kahve, start: CGPoint(x: onX, y: onY), end: CGPoint(x: onX, y: onY + onH), options: [])
// Üst kenarda ince parlak şerit.
ctx.setFillColor(renk(0xFFFFFF, 0.18))
ctx.fill(CGRect(x: onX, y: onY, width: onW, height: 26))
ctx.restoreGState()

// Buhar
ctx.setStrokeColor(renk(0x854F0B, 0.9))
ctx.setLineWidth(cizgi)
for bx in [onX + 120, onX + 240] {
    let b = CGMutablePath()
    b.move(to: CGPoint(x: bx, y: onY - 50))
    b.addCurve(to: CGPoint(x: bx, y: onY - 200),
               control1: CGPoint(x: bx - 50, y: onY - 100),
               control2: CGPoint(x: bx + 50, y: onY - 150))
    ctx.addPath(b)
    ctx.strokePath()
}

// Tabak
ctx.setStrokeColor(renk(0x854F0B))
ctx.setLineWidth(34)
ctx.move(to: CGPoint(x: 290, y: 760))
ctx.addLine(to: CGPoint(x: 830, y: 760))
ctx.strokePath()

ctx.restoreGState()

let resim = ctx.makeImage()!
let rep = NSBitmapImageRep(cgImage: resim)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: cikti))
print("Yazıldı: \(cikti)")

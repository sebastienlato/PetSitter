import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// Renders the PetSitter app icon (1024x1024): a paw whose main pad is a heart.
// Usage: swift make_icon.swift <output-dir>

let size = 1024
let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let space = CGColorSpace(name: CGColorSpace.sRGB)!

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [
        CGFloat((hex >> 16) & 0xFF) / 255, CGFloat((hex >> 8) & 0xFF) / 255, CGFloat(hex & 0xFF) / 255, a,
    ])!
}

func heartPath(center: CGPoint, scale s: CGFloat) -> CGPath {
    let path = CGMutablePath()
    let steps = 400
    for i in 0...steps {
        let t = Double(i) / Double(steps) * 2 * .pi
        let x = 16 * pow(sin(t), 3)
        let y = 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)
        let p = CGPoint(x: center.x + CGFloat(x) * s, y: center.y + CGFloat(y) * s)
        if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
    }
    path.closeSubpath()
    return path
}

func toePath(center: CGPoint, w: CGFloat, h: CGFloat, angle: CGFloat) -> CGPath {
    var t = CGAffineTransform(translationX: center.x, y: center.y).rotated(by: angle * .pi / 180)
    return CGPath(ellipseIn: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), transform: &t)
}

func pawPath() -> CGPath {
    let path = CGMutablePath()
    path.addPath(heartPath(center: CGPoint(x: 512, y: 372), scale: 13.6))
    path.addPath(toePath(center: CGPoint(x: 268, y: 628), w: 132, h: 170, angle: 28))
    path.addPath(toePath(center: CGPoint(x: 756, y: 628), w: 132, h: 170, angle: -28))
    path.addPath(toePath(center: CGPoint(x: 420, y: 772), w: 142, h: 186, angle: 9))
    path.addPath(toePath(center: CGPoint(x: 604, y: 772), w: 142, h: 186, angle: -9))
    return path
}

enum Variant { case light, dark, tinted }

func render(_ variant: Variant) -> CGImage {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let full = CGRect(x: 0, y: 0, width: size, height: size)
    let paw = pawPath()

    switch variant {
    case .light:
        // Warm sunset gradient, top-left to bottom-right.
        let bg = CGGradient(colorsSpace: space, colors: [rgb(0xFFA24C), rgb(0xFF6A3D), rgb(0xF5455C)] as CFArray,
                            locations: [0, 0.55, 1])!
        ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: 1024), end: CGPoint(x: 1024, y: 0), options: [])
        // Soft glow behind the paw.
        let glow = CGGradient(colorsSpace: space, colors: [rgb(0xFFFFFF, 0.28), rgb(0xFFFFFF, 0)] as CFArray, locations: [0, 1])!
        ctx.drawRadialGradient(glow, startCenter: CGPoint(x: 360, y: 760), startRadius: 0,
                               endCenter: CGPoint(x: 360, y: 760), endRadius: 620, options: [])
        // Shadow + paw.
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 40, color: rgb(0x9E2A1E, 0.35))
        ctx.addPath(paw)
        ctx.setFillColor(rgb(0xFFFFFF))
        ctx.fillPath()
        ctx.restoreGState()
        // Subtle cream shading at the bottom of the paw for depth.
        ctx.saveGState()
        ctx.addPath(paw)
        ctx.clip()
        let shade = CGGradient(colorsSpace: space, colors: [rgb(0xFFFFFF, 0), rgb(0xFFE7D6, 0.9)] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(shade, start: CGPoint(x: 512, y: 900), end: CGPoint(x: 512, y: 160), options: [])
        ctx.restoreGState()

    case .dark:
        let bg = CGGradient(colorsSpace: space, colors: [rgb(0x2A221E), rgb(0x120F0D)] as CFArray, locations: [0, 1])!
        ctx.drawLinearGradient(bg, start: CGPoint(x: 0, y: 1024), end: CGPoint(x: 1024, y: 0), options: [])
        ctx.saveGState()
        ctx.addPath(paw)
        ctx.clip()
        let fill = CGGradient(colorsSpace: space, colors: [rgb(0xFFA24C), rgb(0xFF6A3D), rgb(0xF5455C)] as CFArray,
                              locations: [0, 0.5, 1])!
        ctx.drawLinearGradient(fill, start: CGPoint(x: 220, y: 900), end: CGPoint(x: 800, y: 140), options: [])
        ctx.restoreGState()

    case .tinted:
        ctx.setFillColor(rgb(0x000000))
        ctx.fill(full)
        ctx.addPath(paw)
        ctx.setFillColor(rgb(0xFFFFFF))
        ctx.fillPath()
    }
    return ctx.makeImage()!
}

func write(_ image: CGImage, _ name: String) {
    let url = URL(fileURLWithPath: outDir).appendingPathComponent(name)
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    CGImageDestinationFinalize(dest)
    print("wrote \(url.path)")
}

// The App Store icon must be opaque: redraw onto an RGB (no alpha) context.
func opaque(_ image: CGImage) -> CGImage {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
    return ctx.makeImage()!
}

write(opaque(render(.light)), "AppIcon.png")
write(opaque(render(.dark)), "AppIcon-Dark.png")
write(opaque(render(.tinted)), "AppIcon-Tinted.png")

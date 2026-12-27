// Draws the app icons of both platforms. Run from the project folder: swift tools/icons.swift
import AppKit

func color(_ h: Int) -> CGColor { CGColor(srgbRed: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: 1) }

func png(_ path: String, _ s: Int, opaque: Bool, _ draw: (CGContext) -> Void) {
    let c = CGContext(data: nil, width: s, height: s, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                      bitmapInfo: (opaque ? CGImageAlphaInfo.noneSkipLast : .premultipliedLast).rawValue)!
    c.translateBy(x: 0, y: CGFloat(s)); c.scaleBy(x: CGFloat(s), y: -CGFloat(s))
    draw(c)
    let url = URL(fileURLWithPath: path)
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: url)
}

func ground(_ c: CGContext) {
    c.setFillColor(color(0xFFC917)); c.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
    c.setFillColor(color(0x003082)); c.fill(CGRect(x: 0, y: 0.72, width: 1, height: 0.28))
}

/// The conductor's head with the cap, and the digital whistle, scaled around the middle.
func picture(_ c: CGContext, _ scale: CGFloat) {
    c.saveGState(); c.translateBy(x: 0.5, y: 0.5); c.scaleBy(x: scale / 200, y: scale / 200); c.translateBy(x: -150, y: -398)
    func oval(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ h: Int) { c.setFillColor(color(h)); c.fillEllipse(in: CGRect(x: x - rx, y: y - ry, width: 2 * rx, height: 2 * ry)) }
    func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat, _ k: Int) { c.addPath(CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r, transform: nil)); c.setFillColor(color(k)); c.fillPath() }
    oval(100, 408, 10, 14, 0xDFA57A); oval(200, 408, 10, 14, 0xDFA57A)
    box(100, 366, 100, 30, 6, 0x6B4226)
    oval(150, 408, 49, 58, 0xF2C29B)
    oval(117, 428, 18, 15, 0xEE9F86); oval(183, 428, 18, 15, 0xEE9F86)
    oval(131, 402, 5.5, 7.5, 0x20242C); oval(169, 402, 5.5, 7.5, 0x20242C)
    c.setFillColor(color(0x0B1F4B)); c.addLines(between: [(84, 330), (122, 310), (178, 310), (216, 330), (200, 364), (100, 364)].map { CGPoint(x: $0.0, y: $0.1) }); c.closePath(); c.fillPath()
    box(98, 356, 104, 14, 3, 0x003082); box(98, 366, 104, 4, 1, 0xFFC917); box(93, 369, 114, 13, 6.5, 0x20242C)
    oval(150, 342, 12, 12, 0xFFC917); oval(150, 342, 5, 5, 0x003082)
    c.setStrokeColor(color(0x8C3B2E)); c.setLineWidth(4); c.setLineCap(.round)
    c.move(to: CGPoint(x: 134, y: 440)); c.addQuadCurve(to: CGPoint(x: 166, y: 440), control: CGPoint(x: 150, y: 453)); c.strokePath()
    // The digital whistle
    func line(_ h: Int, _ w: CGFloat, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) { c.setStrokeColor(color(h)); c.setLineWidth(w); c.move(to: CGPoint(x: x0, y: y0)); c.addLine(to: CGPoint(x: x1, y: y1)); c.strokePath() }
    line(0x20242C, 27, 178, 486, 192, 466); line(0xD81E2C, 34, 192, 466, 210, 440); oval(212, 436, 11, 8, 0x5E0A12)
    c.restoreGState()
}

func json(_ path: String, _ body: String) {
    let url = URL(fileURLWithPath: path)
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! "{\(body.isEmpty ? "" : body + ",")\"info\":{\"author\":\"xcode\",\"version\":1}}\n".write(to: url, atomically: true, encoding: .utf8)
}

let assets = "apple/Conducteur/Assets.xcassets/"
json(assets + "Contents.json", "")
json(assets + "AccentColor.colorset/Contents.json", #""colors":[{"idiom":"universal","color":{"color-space":"srgb","components":{"red":"0.000","green":"0.188","blue":"0.510","alpha":"1.000"}}}]"#)
json(assets + "AppIcon.appiconset/Contents.json", #""images":[{"filename":"ios.png","idiom":"universal","platform":"ios","size":"1024x1024"}]"#)
png(assets + "AppIcon.appiconset/ios.png", 1024, opaque: true) { ground($0); picture($0, 0.98) }
let res = "android/app/src/main/res/mipmap-xxxhdpi/"
png(res + "ic_launcher_bg.png", 432, opaque: true) { ground($0) }
png(res + "ic_launcher_fg.png", 432, opaque: false) { picture($0, 0.66) }

import SwiftUI

// The same drawing as android/.../Scene.kt, line for line. Change both.

func smooth(_ a: Double, _ b: Double, _ x: Double) -> Double {
    let t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)
}

/// Where everything is, `since` seconds after the whistle was blown.
struct Pose {
    let raise, doors, wave, breath: Double
    let blink, lamp: Bool

    init(since t: Double, clock: Double, doorsBefore: Double) {
        raise = smooth(0, 0.08, t) * (1 - smooth(1.0, 1.4, t))
        doors = max(doorsBefore, smooth(0.7, 1.9, t)) * (1 - smooth(5.0, 6.2, t))
        wave = t < 1.2 ? t : -1
        breath = sin(clock * 1.8)
        blink = clock.truncatingRemainder(dividingBy: 3.7) < 0.13
        lamp = t > 0.4 && t < 2.0 && (t * 4).truncatingRemainder(dividingBy: 1) < 0.5
    }
}

extension Color {
    init(hex: Int, _ alpha: Double = 1) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255, opacity: alpha)
    }
}

/// Draws on a sheet of 390 by 868 that stands at the bottom of the screen, in the middle.
struct Pen {
    var c: GraphicsContext

    init(_ context: GraphicsContext, _ size: CGSize) {
        c = context
        let s = min(size.width / 390, size.height / 784)
        c.translateBy(x: size.width / 2 - 195 * s, y: size.height - 868 * s)
        c.scaleBy(x: s, y: s)
    }

    func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ color: Int, _ alpha: Double = 1) {
        c.fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r, style: .circular), with: .color(Color(hex: color, alpha)))
    }

    func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ color: Int, _ alpha: Double = 1) {
        c.fill(Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: 2 * rx, height: 2 * ry)), with: .color(Color(hex: color, alpha)))
    }

    func shape(_ color: Int, _ p: Double...) {
        c.fill(path(p, close: true), with: .color(Color(hex: color)))
    }

    func line(_ color: Int, _ width: Double, _ p: Double...) {
        c.stroke(path(p, close: false), with: .color(Color(hex: color)), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    /// A curve from the first to the last point, pulled towards the middle one.
    func curve(_ color: Int, _ width: Double, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) {
        var p = Path()
        p.move(to: CGPoint(x: x0, y: y0))
        p.addQuadCurve(to: CGPoint(x: x2, y: y2), control: CGPoint(x: x1, y: y1))
        c.stroke(p, with: .color(Color(hex: color)), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    func ring(_ x: Double, _ y: Double, _ r: Double, _ width: Double, _ color: Int, _ alpha: Double) {
        c.stroke(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(Color(hex: color, alpha)), lineWidth: width)
    }

    func clipped(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ draw: (Pen) -> Void) {
        var inner = self
        inner.c.clip(to: Path(CGRect(x: x, y: y, width: w, height: h)))
        draw(inner)
    }

    private func path(_ p: [Double], close: Bool) -> Path {
        var path = Path()
        path.addLines(stride(from: 0, to: p.count, by: 2).map { CGPoint(x: p[$0], y: p[$0 + 1]) })
        if close { path.closeSubpath() }
        return path
    }
}

private let navy = 0x0B1F4B, cloth = 0x16306B, yellow = 0xFFC917, blue = 0x003082
private let skin = 0xF2C29B, shade = 0xDFA57A, red = 0xD81E2C, dark = 0x20242C

func drawScene(_ p: Pen, _ s: Pose) {
    drawStation(p, s)
    drawConductor(p, s)
}

private func drawStation(_ p: Pen, _ s: Pose) {
    // Sky, train and platform run on past the sheet, for wide and tall screens.
    p.box(-2000, -2000, 4400, 2300, 0, 0xBFE3F2)
    p.box(-2000, 176, 4400, 3, 0, 0x5B6672)
    p.box(-2000, 222, 4400, 40, 12, 0x8E98A3)
    p.box(-2000, 238, 4400, 372, 0, yellow)
    p.box(-2000, 300, 4400, 130, 0, blue)
    p.box(-2000, 575, 4400, 12, 0, blue)
    for x in stride(from: -1820.0, to: 2200, by: 400) { p.box(x, 312, 190, 106, 12, 0x2A3B52); p.box(x + 8, 320, 174, 34, 8, 0x4D6480) }
    p.box(-2000, 610, 4400, 30, 0, 0x2B2F36)

    // The doorway, with the two leaves sliding shut in front of it.
    p.box(222, 268, 158, 342, 8, 0x5B6672)
    p.box(228, 274, 146, 336, 4, 0xF6EDD2)
    p.box(228, 540, 146, 70, 0, 0x8E98A3)
    p.box(298, 274, 6, 300, 3, yellow)
    let slide = (1 - s.doors) * 68
    p.clipped(228, 274, 146, 336) { q in
        for (x, w) in [(228 - slide, 0.0), (301 + slide, 1.0)] {
            q.box(x, 274, 73, 336, 0, 0xF7F8FA)
            q.box(x + 11, 296, 51, 170, 8, 0x2A3B52)
            q.box(x + 11, 296, 51, 50, 8, 0x4D6480)
            q.box(x + w * 71, 274, 2, 336, 0, 0x8E98A3)
            q.box(x + (1 - w) * 71, 274, 2, 336, 0, dark)
        }
    }
    p.oval(301, 254, 7, 7, s.lamp ? 0xFF3B30 : 0x7A2A26)

    p.box(-2000, 640, 4400, 2300, 0, 0xC9CDD2)
    p.box(-2000, 640, 4400, 8, 0, 0x9AA1A9)
    p.box(-2000, 662, 4400, 12, 0, 0xFFFFFF)
    for x in stride(from: -1980.0, to: 2400, by: 60) { p.box(x, 690, 2, 400, 0, 0xB7BCC2) }
}

private func drawConductor(_ p: Pen, _ s: Pose) {
    let r = s.raise, up = s.breath * 1.5 * (1 - r) - 3 * r
    p.oval(150, 786, 92, 12, 0x000000, 0.18)

    // Legs and shoes
    p.shape(navy, 106, 630, 146, 630, 144, 778, 112, 778)
    p.shape(navy, 154, 630, 194, 630, 188, 778, 156, 778)
    p.box(98, 772, 48, 16, 8, dark)
    p.box(154, 772, 48, 16, 8, dark)

    // The arm that hangs down
    p.line(cloth, 34, 215, 496 + up, 232, 570, 224, 626)
    p.line(yellow, 4, 208, 620, 241, 624)
    p.oval(222, 648, 15, 17, skin)

    // Jacket, shirt, tie, buttons
    p.box(84, 468 + up, 132, 186 - up, 34, cloth)
    p.box(90, 560, 120, 94, 8, cloth)
    p.box(134, 440 + up, 32, 44, 8, shade)
    p.shape(0xFFFFFF, 122, 468 + up, 178, 468 + up, 150, 546 + up)
    p.shape(navy, 143, 474 + up, 157, 474 + up, 160, 522 + up, 150, 536 + up, 140, 522 + up)
    p.line(red, 5, 145, 486 + up, 156, 492 + up)
    p.line(red, 5, 144, 502 + up, 157, 509 + up)
    p.line(red, 5, 144, 518 + up, 155, 525 + up)
    p.line(red, 4, 120, 469 + up, 150, 548 + up, 180, 469 + up)
    p.line(navy, 2, 150, 550 + up, 150, 652)
    for y in [572.0, 600, 628] { p.oval(158, y, 4, 4, yellow) }
    p.box(178, 520 + up, 26, 10, 2, yellow)
    p.box(100, 598, 34, 5, 2, navy)
    p.box(172, 598, 30, 5, 2, navy)

    // Head
    p.oval(105, 404 + up, 8, 12, shade)
    p.oval(195, 404 + up, 8, 12, shade)
    p.box(104, 366 + up, 92, 30, 6, 0x6B4226)
    p.oval(150, 402 + up, 44, 52, skin)
    p.oval(118, 420 + up, 10, 8, 0xEE9F86, 0.5)
    p.oval(182, 420 + up, 10, 8, 0xEE9F86, 0.5)
    for x in [132.0, 168] {
        if s.blink { p.line(dark, 3, x - 5, 396 + up, x + 5, 396 + up) } else { p.oval(x, 396 + up, 4, 5.5, dark) }
        p.line(0x6B4226, 4, x - 8, 383 + up - 4 * r, x + 8, 383 + up - 4 * r)
    }
    p.curve(shade, 3, 148, 400 + up, 158, 412 + up, 147, 412 + up)
    if r < 0.5 { p.curve(0x8C3B2E, 3.5, 134, 428 + up, 150, 441 + up, 166, 428 + up) } else { p.oval(150, 431 + up, 12, 8, 0x8C3B2E); p.box(141, 425 + up, 18, 4, 2, 0xFFFFFF) }

    // Cap
    p.shape(navy, 92, 332 + up, 124, 316 + up, 176, 316 + up, 208, 332 + up, 194, 362 + up, 106, 362 + up)
    p.box(104, 354 + up, 92, 16, 3, blue)
    p.box(104, 366 + up, 92, 3, 1, yellow)
    p.box(100, 368 + up, 100, 11, 5.5, dark)
    p.oval(150, 346 + up, 9, 9, yellow)
    p.oval(150, 346 + up, 4, 4, blue)

    // The sound: a ring for each of the two peeps
    let ex = 62 - 10 * r, ey = 570 + up * r, hx = 70 - 14 * r, hy = 634 - 162 * r
    let tx = hx - 6 - 2 * r, ty = hy + 26 - 64 * r
    for start in [0.0, 0.289] {
        let k = (s.wave - start) / 0.6
        if k > 0 && k < 1 { p.ring(tx, ty, 20 + 120 * k, 7, 0xFFFFFF, 1 - k) }
    }

    // The arm with the digital whistle
    p.line(cloth, 34, 86, 496 + up, ex, ey, hx, hy + 22 * r - 14 * (1 - r))
    p.line(dark, 20, hx, hy, (hx + tx) / 2, (hy + ty) / 2)
    p.line(red, 24, (hx + tx) / 2, (hy + ty) / 2, tx, ty)
    p.oval(tx - r, ty + 5 - 11 * r, 8, 5, 0x5E0A12)
    p.oval(hx, hy + 2, 15, 15, skin)
    p.line(shade, 7, hx + 7, hy - 2, hx + 3, hy + 6 - 15 * r)
}

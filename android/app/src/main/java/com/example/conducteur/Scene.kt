package com.example.conducteur

import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.graphics.drawscope.withTransform
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

// The same drawing as apple/Conducteur/Scene.swift, line for line. Change both.

fun smooth(a: Double, b: Double, x: Double): Double {
    val t = ((x - a) / (b - a)).coerceIn(0.0, 1.0)
    return t * t * (3 - 2 * t)
}

private fun steps(from: Double, to: Double, by: Double) = generateSequence(from) { it + by }.takeWhile { it < to }

/** Where everything is, [t] seconds after the whistle was blown. */
class Pose(t: Double, clock: Double, doorsBefore: Double) {
    val raise = smooth(0.0, 0.08, t) * (1 - smooth(1.0, 1.4, t))
    val doors = max(doorsBefore, smooth(0.7, 1.9, t)) * (1 - smooth(5.0, 6.2, t))
    val wave = if (t < 1.2) t else -1.0
    val breath = sin(clock * 1.8)
    val blink = clock % 3.7 < 0.13
    val lamp = t > 0.4 && t < 2.0 && t * 4 % 1 < 0.5
}

/** Draws on a sheet of 390 by 868 that stands at the bottom of the screen, in the middle. */
class Pen(private val d: DrawScope) {
    private val s = min(d.size.width / 390, d.size.height / 784)
    private val left = d.size.width / 2 - 195 * s
    private val top = d.size.height - 868 * s

    private fun on(draw: DrawScope.() -> Unit) = d.withTransform({ translate(left, top); scale(s, s, Offset.Zero) }, draw)
    private fun color(c: Int, alpha: Double = 1.0) = Color(c or (0xFF shl 24)).copy(alpha = alpha.toFloat())
    private fun at(x: Double, y: Double) = Offset(x.toFloat(), y.toFloat())
    private fun size(w: Double, h: Double) = Size(w.toFloat(), h.toFloat())
    private fun stroke(width: Double) = Stroke(width.toFloat(), cap = StrokeCap.Round, join = StrokeJoin.Round)

    fun box(x: Double, y: Double, w: Double, h: Double, r: Double, c: Int, alpha: Double = 1.0) =
        on { drawRoundRect(color(c, alpha), at(x, y), size(w, h), CornerRadius(r.toFloat())) }

    fun oval(x: Double, y: Double, rx: Double, ry: Double, c: Int, alpha: Double = 1.0) =
        on { drawOval(color(c, alpha), at(x - rx, y - ry), size(2 * rx, 2 * ry)) }

    fun shape(c: Int, vararg p: Double) = on { drawPath(path(p).apply { close() }, color(c)) }

    fun line(c: Int, width: Double, vararg p: Double) = on { drawPath(path(p), color(c), style = stroke(width)) }

    /** A curve from the first to the last point, pulled towards the middle one. */
    fun curve(c: Int, width: Double, x0: Double, y0: Double, x1: Double, y1: Double, x2: Double, y2: Double) = on {
        val p = Path().apply { moveTo(x0.toFloat(), y0.toFloat()); quadraticTo(x1.toFloat(), y1.toFloat(), x2.toFloat(), y2.toFloat()) }
        drawPath(p, color(c), style = stroke(width))
    }

    fun ring(x: Double, y: Double, r: Double, width: Double, c: Int, alpha: Double) =
        on { drawCircle(color(c, alpha), r.toFloat(), at(x, y), style = stroke(width)) }

    fun clipped(x: Double, y: Double, w: Double, h: Double, draw: (Pen) -> Unit) = d.clipRect(
        left + s * x.toFloat(), top + s * y.toFloat(), left + s * (x + w).toFloat(), top + s * (y + h).toFloat(),
    ) { draw(this@Pen) }

    private fun path(p: DoubleArray) = Path().apply {
        moveTo(p[0].toFloat(), p[1].toFloat())
        for (i in 2 until p.size step 2) lineTo(p[i].toFloat(), p[i + 1].toFloat())
    }
}

private const val navy = 0x0B1F4B
private const val cloth = 0x16306B
private const val yellow = 0xFFC917
private const val blue = 0x003082
private const val skin = 0xF2C29B
private const val shade = 0xDFA57A
private const val red = 0xD81E2C
private const val dark = 0x20242C

fun drawScene(p: Pen, s: Pose) {
    drawStation(p, s)
    drawConductor(p, s)
}

private fun drawStation(p: Pen, s: Pose) {
    // Sky, train and platform run on past the sheet, for wide and tall screens.
    p.box(-2000.0, -2000.0, 4400.0, 2300.0, 0.0, 0xBFE3F2)
    p.box(-2000.0, 176.0, 4400.0, 3.0, 0.0, 0x5B6672)
    p.box(-2000.0, 222.0, 4400.0, 40.0, 12.0, 0x8E98A3)
    p.box(-2000.0, 238.0, 4400.0, 372.0, 0.0, yellow)
    p.box(-2000.0, 300.0, 4400.0, 130.0, 0.0, blue)
    p.box(-2000.0, 575.0, 4400.0, 12.0, 0.0, blue)
    for (x in steps(-1820.0, 2200.0, 400.0)) { p.box(x, 312.0, 190.0, 106.0, 12.0, 0x2A3B52); p.box(x + 8.0, 320.0, 174.0, 34.0, 8.0, 0x4D6480) }
    p.box(-2000.0, 610.0, 4400.0, 30.0, 0.0, 0x2B2F36)

    // The doorway, with the two leaves sliding shut in front of it.
    p.box(222.0, 268.0, 158.0, 342.0, 8.0, 0x5B6672)
    p.box(228.0, 274.0, 146.0, 336.0, 4.0, 0xF6EDD2)
    p.box(228.0, 540.0, 146.0, 70.0, 0.0, 0x8E98A3)
    p.box(298.0, 274.0, 6.0, 300.0, 3.0, yellow)
    val slide = (1.0 - s.doors) * 68.0
    p.clipped(228.0, 274.0, 146.0, 336.0) { q ->
        for ((x, w) in listOf(228.0 - slide to 0.0, 301.0 + slide to 1.0)) {
            q.box(x, 274.0, 73.0, 336.0, 0.0, 0xF7F8FA)
            q.box(x + 11.0, 296.0, 51.0, 170.0, 8.0, 0x2A3B52)
            q.box(x + 11.0, 296.0, 51.0, 50.0, 8.0, 0x4D6480)
            q.box(x + w * 71.0, 274.0, 2.0, 336.0, 0.0, 0x8E98A3)
            q.box(x + (1.0 - w) * 71.0, 274.0, 2.0, 336.0, 0.0, dark)
        }
    }
    p.oval(301.0, 254.0, 7.0, 7.0, if (s.lamp) 0xFF3B30 else 0x7A2A26)

    p.box(-2000.0, 640.0, 4400.0, 2300.0, 0.0, 0xC9CDD2)
    p.box(-2000.0, 640.0, 4400.0, 8.0, 0.0, 0x9AA1A9)
    p.box(-2000.0, 662.0, 4400.0, 12.0, 0.0, 0xFFFFFF)
    for (x in steps(-1980.0, 2400.0, 60.0)) { p.box(x, 690.0, 2.0, 400.0, 0.0, 0xB7BCC2) }
}

private fun drawConductor(p: Pen, s: Pose) {
    val r = s.raise
    val up = s.breath * 1.5 * (1.0 - r) - 3.0 * r
    p.oval(150.0, 786.0, 92.0, 12.0, 0x000000, 0.18)

    // Legs and shoes
    p.shape(navy, 106.0, 630.0, 146.0, 630.0, 144.0, 778.0, 112.0, 778.0)
    p.shape(navy, 154.0, 630.0, 194.0, 630.0, 188.0, 778.0, 156.0, 778.0)
    p.box(98.0, 772.0, 48.0, 16.0, 8.0, dark)
    p.box(154.0, 772.0, 48.0, 16.0, 8.0, dark)

    // The arm that hangs down
    p.line(cloth, 34.0, 215.0, 496.0 + up, 232.0, 570.0, 224.0, 626.0)
    p.line(yellow, 4.0, 208.0, 620.0, 241.0, 624.0)
    p.oval(222.0, 648.0, 15.0, 17.0, skin)

    // Jacket, shirt, tie, buttons
    p.box(84.0, 468.0 + up, 132.0, 186.0 - up, 34.0, cloth)
    p.box(90.0, 560.0, 120.0, 94.0, 8.0, cloth)
    p.box(134.0, 440.0 + up, 32.0, 44.0, 8.0, shade)
    p.shape(0xFFFFFF, 122.0, 468.0 + up, 178.0, 468.0 + up, 150.0, 546.0 + up)
    p.shape(navy, 143.0, 474.0 + up, 157.0, 474.0 + up, 160.0, 522.0 + up, 150.0, 536.0 + up, 140.0, 522.0 + up)
    p.line(red, 5.0, 145.0, 486.0 + up, 156.0, 492.0 + up)
    p.line(red, 5.0, 144.0, 502.0 + up, 157.0, 509.0 + up)
    p.line(red, 5.0, 144.0, 518.0 + up, 155.0, 525.0 + up)
    p.line(red, 4.0, 120.0, 469.0 + up, 150.0, 548.0 + up, 180.0, 469.0 + up)
    p.line(navy, 2.0, 150.0, 550.0 + up, 150.0, 652.0)
    for (y in listOf(572.0, 600.0, 628.0)) { p.oval(158.0, y, 4.0, 4.0, yellow) }
    p.box(178.0, 520.0 + up, 26.0, 10.0, 2.0, yellow)
    p.box(100.0, 598.0, 34.0, 5.0, 2.0, navy)
    p.box(172.0, 598.0, 30.0, 5.0, 2.0, navy)

    // Head
    p.oval(105.0, 404.0 + up, 8.0, 12.0, shade)
    p.oval(195.0, 404.0 + up, 8.0, 12.0, shade)
    p.box(104.0, 366.0 + up, 92.0, 30.0, 6.0, 0x6B4226)
    p.oval(150.0, 402.0 + up, 44.0, 52.0, skin)
    p.oval(118.0, 420.0 + up, 10.0, 8.0, 0xEE9F86, 0.5)
    p.oval(182.0, 420.0 + up, 10.0, 8.0, 0xEE9F86, 0.5)
    for (x in listOf(132.0, 168.0)) {
        if (s.blink) { p.line(dark, 3.0, x - 5.0, 396.0 + up, x + 5.0, 396.0 + up) } else { p.oval(x, 396.0 + up, 4.0, 5.5, dark) }
        p.line(0x6B4226, 4.0, x - 8.0, 383.0 + up - 4.0 * r, x + 8.0, 383.0 + up - 4.0 * r)
    }
    p.curve(shade, 3.0, 148.0, 400.0 + up, 158.0, 412.0 + up, 147.0, 412.0 + up)
    if (r < 0.5) { p.curve(0x8C3B2E, 3.5, 134.0, 428.0 + up, 150.0, 441.0 + up, 166.0, 428.0 + up) } else { p.oval(150.0, 431.0 + up, 12.0, 8.0, 0x8C3B2E); p.box(141.0, 425.0 + up, 18.0, 4.0, 2.0, 0xFFFFFF) }

    // Cap
    p.shape(navy, 92.0, 332.0 + up, 124.0, 316.0 + up, 176.0, 316.0 + up, 208.0, 332.0 + up, 194.0, 362.0 + up, 106.0, 362.0 + up)
    p.box(104.0, 354.0 + up, 92.0, 16.0, 3.0, blue)
    p.box(104.0, 366.0 + up, 92.0, 3.0, 1.0, yellow)
    p.box(100.0, 368.0 + up, 100.0, 11.0, 5.5, dark)
    p.oval(150.0, 346.0 + up, 9.0, 9.0, yellow)
    p.oval(150.0, 346.0 + up, 4.0, 4.0, blue)

    // The sound: a ring for each of the two peeps
    val ex = 62.0 - 10.0 * r
    val ey = 570.0 + up * r
    val hx = 70.0 - 14.0 * r
    val hy = 634.0 - 162.0 * r
    val tx = hx - 6.0 - 2.0 * r
    val ty = hy + 26.0 - 64.0 * r
    for (start in listOf(0.0, 0.289)) {
        val k = (s.wave - start) / 0.6
        if (k > 0.0 && k < 1.0) { p.ring(tx, ty, 20.0 + 120.0 * k, 7.0, 0xFFFFFF, 1.0 - k) }
    }

    // The arm with the digital whistle
    p.line(cloth, 34.0, 86.0, 496.0 + up, ex, ey, hx, hy + 22.0 * r - 14.0 * (1.0 - r))
    p.line(dark, 20.0, hx, hy, (hx + tx) / 2.0, (hy + ty) / 2.0)
    p.line(red, 24.0, (hx + tx) / 2.0, (hy + ty) / 2.0, tx, ty)
    p.oval(tx - r, ty + 5.0 - 11.0 * r, 8.0, 5.0, 0x5E0A12)
    p.oval(hx, hy + 2.0, 15.0, 15.0, skin)
    p.line(shade, 7.0, hx + 7.0, hy - 2.0, hx + 3.0, hy + 6.0 - 15.0 * r)
}

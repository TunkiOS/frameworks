import Testing
import QuartzCorePrivate

// The numbers are levels of 255 that the system gives, rendered with CARenderer from layers of plain colors on macOS 27.0.

private func color(_ red: Double, _ green: Double, _ blue: Double) -> PixelColor { PixelColor(red, green, blue) }

private func levels(_ color: PixelColor) -> [Int] { [color.red, color.green, color.blue].map { Int(($0 * 255).rounded()) } }

private func near(_ a: [Int], _ b: [Int], _ tolerance: Int = 1) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= tolerance } }

private let red = color(1, 0, 0), green = color(0, 1, 0), blue = color(0, 0, 1), sky = color(0.2, 0.5, 0.8)
private let black = color(0, 0, 0), white = color(1, 1, 1), gray = color(0.5, 0.5, 0.5), sand = color(0.9, 0.6, 0.3)

@Test func colorFiltersMatchTheSystem() {
    #expect(near(levels(ColorMatrix.saturate(0).apply(sky)), [117, 117, 117]))
    #expect(near(levels(ColorMatrix.saturate(0.5).apply(red)), [155, 27, 27]))
    #expect(near(levels(ColorMatrix.saturate(1.8).apply(sand)), [255, 144, 8]))
    #expect(near(levels(ColorMatrix.brightness(0.2).apply(sand)), [255, 204, 128]))
    #expect(near(levels(ColorMatrix.contrast(0.5).apply(sand)), [178, 140, 102]))
    #expect(near(levels(ColorMatrix.invert.apply(sand)), [26, 102, 178]))
    #expect(near(levels(ColorMatrix.hueRotate(1).apply(red)), [117, 56, 0]))
    #expect(near(levels(ColorMatrix.hueRotate(1).apply(sky)), [155, 96, 220]))
    #expect(ColorMatrix([1, 2, 3]) == nil)
}

@Test func vibrancyMatchesTheSystem() {
    let matrix = Vibrancy.matrix(ColorMatrix([0.9363, -0.3219, -0.0619, 0, 0.0487, -0.1636, 0.7787, -0.0626, 0, 0.0487,
                                              -0.1642, -0.3209, 1.0376, 0, 0.0488, 0, 0, 0, 1, 0])!)
    let whole = PixelColor(1, 1, 1, 1), half = PixelColor(0.5, 0.5, 0.5, 0.5), redHalf = PixelColor(0.5, 0, 0, 0.5)
    #expect(near(levels(matrix.over(sand, content: whole)), [173, 89, 6]))
    #expect(near(levels(matrix.over(sand, content: half)), [201, 121, 41]))
    #expect(near(levels(matrix.over(white, content: red)), [153, 153, 154]))

    let light = Vibrancy.light(color(0.6, 0.6, 0.6), PixelColor(0, 0, 0, 0.04))
    #expect(near(levels(light.over(sand, content: whole)), [211, 85, 0]))
    #expect(near(levels(light.over(sky, content: half)), [0, 86, 187]))
    #expect(near(levels(light.over(white, content: whole)), [245, 245, 245]) && near(levels(light.over(green, content: whole)), [0, 252, 0]))
    #expect(near(levels(light.over(gray, content: redHalf)), [86, 64, 64]) && levels(light.over(sand, content: black)) == [0, 0, 0])
    let extra = Vibrancy.light(color(0.2509, 0.2509, 0.2509), PixelColor(0, 0, 0.3137, 0.05))
    #expect(near(levels(extra.over(white, content: whole)), [242, 242, 246]) && near(levels(extra.over(sand, content: whole)), [151, 0, 0], 2))

    let dark = Vibrancy.dark(color(0.6392, 0.6392, 0.6392), PixelColor(0, 0, 0, 0))
    #expect(near(levels(dark.over(sand, content: whole)), [255, 255, 213]) && near(levels(dark.over(gray, content: half)), [241, 241, 241]))
    #expect(near(levels(dark.over(sky, content: black)), [51, 128, 204]))
    let mixed = Vibrancy.dark(color(0.6392, 0.6392, 0.6392), PixelColor(0.2, 0.2, 0.2, 0.5))
    #expect(near(levels(mixed.over(red, content: whole)), [216, 10, 10]) && near(levels(mixed.over(black, content: whole)), [25, 25, 25]))
    #expect(near(levels(mixed.over(blue, content: redHalf)), [9, 0, 208]) && near(levels(mixed.over(red, content: black)), [206, 0, 0]))
}

/// A picture whose rows are red up to `line` and blue from there.
private func halves(width: Int, height: Int, line: Int) -> PixelPicture {
    PixelPicture(width: width, height: height, pixels: (0..<height).flatMap { y in
        (0..<width).flatMap { _ in y < line ? [255, 0, 0, 255] : [0, 0, 255, 255] as [UInt8] }
    })
}

@Test func blursMatchTheSystem() {
    // 100 by 60 points of a backdrop that lies from 20 above the line to 40 below, at radius 10.
    var picture = halves(width: 100, height: 60, line: 20)
    picture.blur(radius: 10, keepsEdges: true)
    let rows = [0, 4, 10, 19, 20, 30, 40, 59]
    #expect(near(rows.map { Int(picture.pixels[($0 * 100 + 50) * 4]) }, [242, 235, 208, 131, 120, 35, 5, 0], 6))
    #expect(picture.pixels.enumerated().allSatisfy { $0.offset % 4 != 3 || $0.element >= 254 }, "edges keep their strength")
    // Without that, half of a pixel at the edge is what lies past it: nothing.
    picture = halves(width: 100, height: 60, line: 0)
    picture.blur(radius: 10, keepsEdges: false)
    #expect(near([Int(picture.pixels[30 * 400 + 3]), Int(picture.pixels[(30 * 100 + 50) * 4 + 3])], [133, 255], 8))
}

@Test func wideBlursOfSmallAndUnevenPictures() {
    var plain = PixelPicture(width: 7, height: 3, pixels: Array(repeating: [10, 20, 30, 255], count: 21).flatMap { $0 })
    let before = plain
    plain.blur(radius: 30, keepsEdges: true)
    #expect(zip(plain.pixels, before.pixels).allSatisfy { abs(Int($0) - Int($1)) <= 1 })
    var same = before
    same.blur(radius: 0, keepsEdges: true)
    #expect(same == before)
}

@Test func picturesTakeFilters() {
    var picture = PixelPicture(width: 3, height: 1, pixels: [255, 0, 0, 255, 128, 0, 0, 128, 0, 0, 0, 0])
    picture.apply(.invert)
    #expect(picture.pixels == [0, 255, 255, 255, 0, 128, 128, 128, 0, 0, 0, 0], "straight colors change, and clear pixels stay clear")
    let behind = PixelPicture(width: 2, height: 1, pixels: [128, 128, 128, 255, 128, 128, 128, 255])
    let content = PixelPicture(width: 2, height: 1, pixels: [255, 255, 255, 255, 0, 0, 0, 0])
    let shown = behind.vibrant(content, .matrix(.invert))
    #expect(near(shown.pixels.map(Int.init), [127, 127, 127, 255, 0, 0, 0, 0]))
}

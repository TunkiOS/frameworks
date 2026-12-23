import Testing
@testable import CoreVideoPrivate

@Test func codesAsText() {
    #expect(PixelFormatCode("BGRA").text == "BGRA")
    #expect(PixelFormatCode(32).text == "32")
    #expect(PixelFormatCode("BGRA").number == 0x4247_5241)
}

@Test func codePoints() {
    #expect(ColorCodePoints.primaries.name(of: 1) == "ITU_R_709_2" && ColorCodePoints.primaries.number(of: "P3_D65") == 12)
    #expect(ColorCodePoints.transferFunction.number(of: "ITU_R_2100_HLG") == 18 && ColorCodePoints.transferFunction.number(of: "ITU_R_2020") == 14)
    #expect(ColorCodePoints.matrix.name(of: 6) == "ITU_R_601_4" && ColorCodePoints.transferFunction.name(of: 14) == "ITU_R_709_2")
    #expect(ColorCodePoints.primaries.name(of: 3) == "ColorPrimaries#3" && ColorCodePoints.primaries.name(of: 2) == nil)
    for points in [ColorCodePoints.primaries, .transferFunction, .matrix] {
        #expect(points.number(of: nil) == 2 && points.number(of: "foo") == 2)
        // Three transfer functions are the same as that of BT.709, whose name they have.
        for number in 3..<30 where points != .transferFunction || ![6, 14, 15].contains(number) { if let name = points.name(of: number) { #expect(points.number(of: name) == number) } }
    }
}

@Test func geometry() {
    var image = ImageGeometry(width: 720, height: 480)
    #expect(image.cleanRect == (0, 0, 720, 480) && image.displaySize == (720, 480))
    image.aperture = CleanAperture(width: 704, height: 470, right: 2, down: 3)
    #expect(image.cleanRect == (10, 2, 704, 470) && image.displaySize == (704, 470))
    image.pixelAspect = (40, 33)
    #expect(abs(image.displaySize.width - 704 * 40 / 33) < 1 && image.displaySize.height == 470)
    image.display = (1000, 500)
    #expect(image.displaySize == (1000, 500))
}

@Test func shelvesKeepMemoryForAWhile() {
    var shelf = BufferShelf<Int>(minimumCount: 1, maximumAge: 1)
    let counted = [nil, 2, 2, 0].map { shelf.count(threshold: $0) }
    #expect(counted == [true, true, false, false] && shelf.inUse == 2)
    let none = shelf.memory { _ in true }
    #expect(none == nil)
    shelf.giveBack(1, now: 0)
    shelf.giveBack(2, now: 0.5)
    #expect(shelf.inUse == 0 && shelf.freeCount == 2)
    // One is kept for good, and that is the newest.
    var old = shelf
    old.removeAged(now: 5)
    let newest = old.memory { _ in true }
    #expect(newest == 2 && old.freeCount == 0)
    // What got no memory only stops being counted.
    let again = shelf.count(threshold: 1), memory = shelf.memory { $0 != 2 }
    #expect(again && memory == 1)
    shelf.giveBack(nil, now: 0.6)
    #expect(shelf.inUse == 0 && shelf.freeCount == 1)
    shelf.removeAll()
    #expect(shelf.freeCount == 0)
}

@Test func clocksCountRefreshes() {
    let clock = RefreshClock(rate: 60, frequency: 24_000_000, origin: 1000)
    #expect(clock.period == 400_000)
    #expect(clock.refresh(after: 0) == 1000 && clock.refresh(after: 1000) == 401_000 && clock.refresh(after: 400_999) == 401_000)
    #expect(RefreshClock(rate: 0, frequency: 600, origin: 0).period == 10)
    #expect(RefreshClock(rate: .nan, frequency: 600, origin: 0).period == 10)
}

@Test func profiles() {
    let profile = ColorProfile(primaries: 1, transferFunction: 13)
    // The primaries of sRGB in the light of D50, from its published profile.
    for (column, known) in zip(profile.colorants, [[0.4361, 0.2225, 0.0139], [0.3851, 0.7169, 0.0971], [0.1431, 0.0606, 0.7141]]) {
        for (value, expected) in zip(column, known) { #expect(abs(value - expected) < 0.0005) }
    }
    #expect(abs(profile.curve.light(0.5) - 0.2140) < 0.0001 && abs(profile.curve.light(0.02) - 0.02 / 12.92) < 1e-9)
    #expect(ColorProfile(primaries: 1, transferFunction: 1).curve.power == 1.961)
    #expect(ColorProfile(primaries: 1, transferFunction: 2, gamma: 2.2).curve.power == 2.2)
    #expect(ColorProfile(primaries: 1, transferFunction: 16, gamma: 2.2).curve.power == 1.8)
    #expect(ColorProfile(primaries: 2, transferFunction: 1) == ColorProfile(primaries: 22, transferFunction: 1))
    let file = profile.file(named: "Test")
    #expect(file.count == file[..<4].reduce(0) { $0 << 8 | Int($1) } && Array(file[36..<40]) == Array("acsp".utf8))
}

@Test func metalFormats() {
    // BGRA8Unorm, R8Unorm, RGBA16Float and an unknown one.
    #expect([80, 10, 115, 9999].map(MetalFormats.bytesPerPixel) == [4, 1, 8, nil])
}

import Testing
@testable import UIKitPrivate

@Test func rangeKeepsTheValueInside() {
    var range = ValueRange<Float>(minimum: 0, maximum: 1, value: 0)
    range.setValue(5)
    #expect(range.value == 1)
    range.setValue(-2)
    #expect(range.value == 0)
    range.setValue(.nan)
    #expect(range.value == 1)
}

@Test func limitsPushEachOther() {
    var range = ValueRange<Double>(minimum: 0, maximum: 10, value: 5)
    range.setMinimum(7)
    #expect(range.value == 7)
    range.setMinimum(20)
    #expect(range.minimum == 20 && range.maximum == 20 && range.value == 20)
    range.setMaximum(-5)
    #expect(range.minimum == -5 && range.maximum == -5 && range.value == -5)
}

@Test func fractions() {
    var range = ValueRange<Double>(minimum: 10, maximum: 20, value: 15)
    #expect(range.fraction == 0.5)
    #expect(range.value(atFraction: 0.25) == 12.5)
    #expect(range.value(atFraction: 3) == 20)
    range.setMaximum(10)
    #expect(range.fraction == 0)
}

@Test func stepping() {
    let range = ValueRange<Double>(minimum: 0, maximum: 10, value: 8)
    #expect(range.stepped(by: 4, direction: 1, wraps: false) == 10)
    #expect(range.stepped(by: 4, direction: 1, wraps: true) == 0)
    #expect(range.stepped(by: 4, direction: -1, wraps: false) == 4)
    let low = ValueRange<Double>(minimum: 0, maximum: 10, value: 1)
    #expect(low.stepped(by: 4, direction: -1, wraps: false) == 0)
    #expect(low.stepped(by: 4, direction: -1, wraps: true) == 10)
    let top = ValueRange<Double>(minimum: 0, maximum: 10, value: 10)
    #expect(!top.canStep(direction: 1, wraps: false) && top.canStep(direction: -1, wraps: false))
    #expect(top.canStep(direction: 1, wraps: true))
}

@Test func stateTablesFallBack() {
    var normal = StateValueTable<String>(fallback: .normal)
    normal.set("N", for: 0)
    #expect(normal.value(for: 1) == "N" && normal.exact(1) == nil)
    var none = StateValueTable<String>(fallback: .none)
    none.set("N", for: 0)
    #expect(none.value(for: 1) == nil && none.value(for: 0) == "N")
    var button = StateValueTable<String>(fallback: .button)
    button.set("N", for: 0)
    button.set("H", for: 1)
    button.set("S", for: 4)
    #expect(button.value(for: 3) == "H")
    #expect(button.value(for: 5) == "N")
    #expect(button.value(for: 6) == "N")
    #expect(button.value(for: 4) == "S")
    button.set(nil, for: 1)
    #expect(button.value(for: 1) == "N")
}

@Test func sliderGeometry() {
    let bounds = Box(x: 0, y: 0, width: 200, height: 34)
    let track = SliderGeometry.trackRect(bounds: bounds)
    #expect(track == Box(x: 0, y: 14, width: 200, height: 6))
    #expect(SliderGeometry.thumbRect(bounds: bounds, track: track, fraction: 0.5) == Box(x: 82, y: 5, width: 37, height: 24))
    #expect(SliderGeometry.thumbRect(bounds: bounds, track: track, fraction: 1) == Box(x: 163, y: 5, width: 37, height: 24))
    #expect(SliderGeometry.fraction(atThumbCenter: 18.5, track: track) == 0)
    #expect(SliderGeometry.fraction(atThumbCenter: 100, track: track) == 0.5)
    #expect(SliderGeometry.fraction(atThumbCenter: 900, track: track) == 1)
    let withImages = SliderGeometry.trackRect(bounds: bounds, minimumImageWidth: 20, maximumImageWidth: 10)
    #expect(withImages == Box(x: 31, y: 14, width: 148, height: 6))
    let image = SliderGeometry.valueImageRect(bounds: bounds, imageWidth: 40, imageHeight: 68, atMaximumEnd: true)
    #expect(image == Box(x: 160, y: -17, width: 40, height: 68))
    #expect(SliderGeometry.valueImageRect(bounds: bounds, imageWidth: 0, imageHeight: 0, atMaximumEnd: false) == .zero)
    #expect(SliderGeometry.fittingSize(minimumImage: (40, 68), maximumImage: (40, 68)) == (139, 68))
    #expect(SliderGeometry.fittingSize(minimumImage: (0, 0), maximumImage: (0, 0)) == (37, 34))
}

@Test func boxEdges() {
    let box = Box(x: 1, y: 2, width: 10, height: 20)
    #expect(box.maxX == 11 && box.maxY == 22 && box.midX == 6 && box.midY == 12)
    #expect(box.contains(x: 1, y: 2) && !box.contains(x: 11, y: 5))
}

/// From right to left the slider's low end and the image before it are at the right; read on Mac Catalyst 27.0.
@Test func sliderGeometryFromRightToLeft() {
    let bounds = Box(x: 0, y: 0, width: 200, height: 34)
    let track = SliderGeometry.trackRect(bounds: bounds)
    #expect(SliderGeometry.thumbRect(bounds: bounds, track: track, fraction: 0, rightToLeft: true).x == 163)
    #expect(SliderGeometry.thumbRect(bounds: bounds, track: track, fraction: 1, rightToLeft: true).x == 0)
    #expect(SliderGeometry.fraction(atThumbCenter: 18.5, track: track, rightToLeft: true) == 1)
    #expect(SliderGeometry.fraction(atThumbCenter: 900, track: track, rightToLeft: true) == 0)
    let usual = SliderGeometry.trackRect(bounds: bounds, minimumImageWidth: 20, maximumImageWidth: 10)
    let turned = SliderGeometry.trackRect(bounds: bounds, minimumImageWidth: 20, maximumImageWidth: 10, rightToLeft: true)
    #expect(turned.x == 200 - usual.maxX && turned.width == usual.width)
}

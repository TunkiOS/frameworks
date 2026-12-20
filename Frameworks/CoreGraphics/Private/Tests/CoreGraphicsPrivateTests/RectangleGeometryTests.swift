import CoreGraphicsPrivate
import Testing

@Test func rectangleGeometry() {
    let a = RectangleGeometry(x: 1.0, y: 2, width: 3, height: 4)
    let touching = RectangleGeometry(x: 4.0, y: 2, width: 2, height: 3)
    #expect(a.intersection(touching) == RectangleGeometry(x: 4, y: 2, width: 0, height: 3))
    #expect(!a.intersects(touching))
    #expect(a.contains(.null))
    #expect(a.union(.null) == a)
    #expect(a.inset(dx: 1.5, dy: 2) == RectangleGeometry(x: 2.5, y: 4, width: 0, height: 0))
    #expect(RectangleGeometry(x: 5.0, y: 7, width: -4, height: -6).standardized == RectangleGeometry(x: 1, y: 1, width: 4, height: 6))
    #expect(RectangleGeometry<Double>.infinite.contains(a))
    #expect(RectangleGeometry<Double>.null.divided(amount: 1, edge: 0).slice == .null)
}

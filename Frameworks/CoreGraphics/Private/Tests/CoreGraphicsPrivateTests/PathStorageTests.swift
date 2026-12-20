import CoreGraphicsPrivate
import Silica
import Testing

@Test func transformedPathInsertion() {
    let storage = PathStorage()
    storage.path.move(to: Point(x: 1, y: 2))
    let offset = AffineTransform(translationX: 10, y: 20)
    storage.append(transform: offset) { $0.addLine(to: Point(x: 3, y: 4)) }
    #expect(storage.path.elements == [.move(to: Point(x: 1, y: 2)), .line(to: Point(x: 13, y: 24))])
}

@Test func rectangleRecognition() {
    let rect = Rect(x: 1, y: 2, width: 10, height: 8)
    let storage = PathStorage(path: Path(rect))
    #expect(storage.rectangle == rect)
    storage.path.addLine(to: Point(x: 20, y: 10))
    #expect(storage.rectangle == nil)
}

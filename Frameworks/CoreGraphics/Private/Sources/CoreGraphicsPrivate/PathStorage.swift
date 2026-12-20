import Silica

/// Shared CoreGraphics path value backed by Silica's geometry.
public final class PathStorage {
    public var path: Silica.Path

    public init(path: Silica.Path = Silica.Path()) {
        self.path = path
    }

    /// Applies the transform only to newly introduced path elements.
    public func append(transform: Silica.AffineTransform?, _ body: (inout Silica.Path) -> Void) {
        guard let transform else { body(&path); return }
        guard let inverse = transform.invertedIfPossible() else {
            var addition = Silica.Path()
            body(&addition)
            path.addPath(addition, transform: transform)
            return
        }
        var temporary = path.applying(inverse)
        let previous = temporary.elements.count
        body(&temporary)
        path.elements.append(contentsOf: temporary.elements.dropFirst(previous).map { $0.applying(transform) })
    }

    public var rectangle: Silica.Rect? {
        let elements = path.elements
        guard elements.count == 5, case let .move(first) = elements[0],
              case let .line(second) = elements[1], case let .line(third) = elements[2],
              case let .line(fourth) = elements[3], case .closeSubpath = elements[4] else { return nil }
        let points = [first, second, third, fourth]
        let rect = path.controlPointBounds
        let corners = Set([Silica.Point(x: rect.minX, y: rect.minY), Silica.Point(x: rect.maxX, y: rect.minY),
                           Silica.Point(x: rect.maxX, y: rect.maxY), Silica.Point(x: rect.minX, y: rect.maxY)])
        guard Set(points) == corners else { return nil }
        for (a, b) in zip(points, [second, third, fourth, first]) where a.x != b.x && a.y != b.y { return nil }
        return rect
    }
}

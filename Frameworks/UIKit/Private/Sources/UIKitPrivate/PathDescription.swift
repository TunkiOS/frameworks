import Foundation

/// The text a Bezier path prints for itself, as observed with `description` on the system's
/// `UIBezierPath` on Mac Catalyst 27.0: the class's name and the object's address, then the
/// outline's elements in order, each in angle brackets, separated by a comma and a line break.
///
/// ```
/// <UIBezierPath: 0x600000c0a000; <MoveTo {0, 0}>,
///  <LineTo {3, 0}>,
///  <Close>
/// ```
///
/// A path with elements has no bracket closing the whole text: the last element's bracket ends it.
/// An empty path is `<UIBezierPath: 0x600000c0a000;>`.
public enum PathDescription {
    /// A point as the geometry string functions write it, `{x, y}`, each number to seventeen
    /// significant digits: `{1.5, -2.25}`, `{10000000, 0.33333333333333331}`, `{1e+20, -0}`.
    public static func point(_ point: PathArchive.Point) -> String {
        "{\(ListContentDescription.coordinate(point.x)), \(ListContentDescription.coordinate(point.y))}"
    }

    /// One element, or nil for a kind that is none of Core Graphics' five or that lacks its points.
    ///
    /// The points of an element are in Core Graphics' order, control points first; the text names
    /// the end point first. A quadratic curve separates its end from its control point with a
    /// hyphen, and a cubic curve writes its three points with spaces only.
    public static func element(_ element: PathArchive.Element) -> String? {
        guard PathArchive.pointCount(of: element.kind) == element.points.count else { return nil }
        let points = element.points.map(point)
        switch element.kind {
        case 0: return "<MoveTo \(points[0])>"
        case 1: return "<LineTo \(points[0])>"
        case 2: return "<QuadCurveTo \(points[1]) - \(points[0])>"
        case 3: return "<CurveTo \(points[2]) \(points[0]) \(points[1])>"
        default: return "<Close>"
        }
    }

    /// The whole text for a class name, an address and the outline's elements.
    public static func text(name: String, address: UInt, elements: [PathArchive.Element]) -> String {
        let start = "<\(name): 0x\(String(address, radix: 16));"
        let written = elements.compactMap(element)
        guard !written.isEmpty else { return start + ">" }
        return start + " " + written.joined(separator: ",\n ")
    }
}

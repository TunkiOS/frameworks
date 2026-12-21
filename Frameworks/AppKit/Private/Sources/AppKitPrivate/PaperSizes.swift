import Foundation

/// The standard papers by their PWG names, in points, upright.
public enum PaperSizes {
    /// One paper.
    public struct Paper: Equatable, Sendable {
        /// The PWG name, such as na-letter.
        public var name: String
        /// The width upright, in points.
        public var width: Double
        /// The height upright, in points.
        public var height: Double
        /// The name shown to the user.
        public var localizedName: String
    }

    /// The papers known by name.
    public static let papers: [Paper] = [
        Paper(name: "na-letter", width: 612, height: 792, localizedName: "US Letter"),
        Paper(name: "na-legal", width: 612, height: 1008, localizedName: "US Legal"),
        Paper(name: "tabloid", width: 792, height: 1224, localizedName: "Tabloid"),
        Paper(name: "iso-a3", width: 841.89, height: 1190.55, localizedName: "A3"),
        Paper(name: "iso-a4", width: 595.28, height: 841.89, localizedName: "A4"),
        Paper(name: "iso-a5", width: 419.53, height: 595.28, localizedName: "A5"),
        Paper(name: "jis-b5", width: 515.91, height: 728.5, localizedName: "JIS B5"),
        Paper(name: "iso-b5", width: 498.9, height: 708.66, localizedName: "B5"),
        Paper(name: "na-number-10-envelope", width: 296.97, height: 684, localizedName: "#10 Envelope"),
    ]

    /// The paper of a name.
    public static func paper(named name: String) -> Paper? { papers.first { $0.name == name } }

    /// The paper of a size, upright or turned, to within a point either way.
    public static func paper(width: Double, height: Double) -> Paper? {
        func same(_ a: Double, _ b: Double) -> Bool { abs(a - b) <= 1 }
        return papers.first {
            (same($0.width, width) && same($0.height, height)) || (same($0.width, height) && same($0.height, width))
        }
    }

    /// The size of a paper as it lies: turned for landscape.
    public static func oriented(width: Double, height: Double, landscape: Bool) -> (width: Double, height: Double) {
        let short = min(width, height), long = max(width, height)
        return landscape ? (long, short) : (short, long)
    }

    /// The edges of the paper a printer cannot reach, in points: left, right, top, bottom.
    public static let unprintableEdges = (left: 18.0, right: 18.0, top: 18.0, bottom: 40.0)

    /// The part of a paper of the size that can be printed on, origin at the bottom left.
    public static func imageableBounds(width: Double, height: Double) -> (x: Double, y: Double, width: Double, height: Double) {
        let edges = unprintableEdges
        return (edges.left, edges.bottom, max(width - edges.left - edges.right, 0), max(height - edges.top - edges.bottom, 0))
    }
}

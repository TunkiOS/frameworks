import CoreFoundation
import Foundation

extension AttributedString {
    /// How far apart the baselines of a paragraph's lines are.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public struct LineHeight: Codable, Hashable, Sendable {
        // QUIRK: the encoded form is an object with a `baselineInterval` key, whose value names
        // one of these cases and its value, and the presets are multiples of 1, 1.2 and 1.5.
        // Observed by encoding each public value as JSON on macOS 27.0.1; pinned by
        // checkLineHeights in Tests/OverlayTests.swift.
        private enum Interval: Codable, Hashable, Sendable {
            case variable
            case multiple(factor: CGFloat)
            case leading(increase: CGFloat)
            case exact(points: CGFloat)
        }

        private let baselineInterval: Interval

        private init(_ interval: Interval) { baselineInterval = interval }

        /// As high as each line's own fonts need.
        public static var variable: LineHeight { LineHeight(.variable) }
        /// The usual height: 1.2 times the font's size.
        public static var normal: LineHeight { multiple(factor: 1.2) }
        /// No more than the font's size.
        public static var tight: LineHeight { multiple(factor: 1) }
        /// Half again the font's size.
        public static var loose: LineHeight { multiple(factor: 1.5) }

        /// A multiple of the font's size.
        public static func multiple(factor: CGFloat) -> LineHeight { LineHeight(.multiple(factor: factor)) }
        /// The font's size and some points more.
        public static func leading(increase: CGFloat) -> LineHeight { LineHeight(.leading(increase: increase)) }
        /// The same number of points for any font.
        public static func exact(points: CGFloat) -> LineHeight { LineHeight(.exact(points: points)) }
    }
}

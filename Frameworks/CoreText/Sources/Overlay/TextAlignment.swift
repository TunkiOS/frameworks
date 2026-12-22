import Foundation

extension AttributedString {
    /// Which side of its container a paragraph's lines keep to.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public enum TextAlignment: CaseIterable, Codable, Hashable, Sendable {
        /// Lines start at the left edge.
        case left
        /// Lines are centered.
        case center
        /// Lines end at the right edge.
        case right
    }
}

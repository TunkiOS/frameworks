import Foundation

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension AttributeScopes {
    /// The attributes Core Text adds to attributed strings.
    public struct CoreTextAttributes {}
}

@available(*, unavailable)
extension AttributeScopes.CoreTextAttributes: Sendable {}

@available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
extension AttributeScopes.CoreTextAttributes {
    /// The attribute for the height of a paragraph's lines.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    @frozen public enum LineHeightAttribute: AttributedStringKey {
        /// What the attribute holds.
        public typealias Value = AttributedString.LineHeight
        /// The name the attribute is stored by.
        public static let name = "CoreText.LineHeight"
        /// The attribute covers whole paragraphs.
        public static let runBoundaries: AttributedString.AttributeRunBoundaries? = .paragraph
    }

    /// The attribute for the alignment of a paragraph's lines.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    @frozen public enum TextAlignmentAttribute: CodableAttributedStringKey {
        /// What the attribute holds.
        public typealias Value = AttributedString.TextAlignment
        /// The name the attribute is stored by.
        public static let name = "CoreText.TextAlignment"
        /// The attribute covers whole paragraphs.
        public static let runBoundaries: AttributedString.AttributeRunBoundaries? = .paragraph
    }
}

@available(*, unavailable)
extension AttributeScopes.CoreTextAttributes.LineHeightAttribute: Sendable {}

@available(*, unavailable)
extension AttributeScopes.CoreTextAttributes.TextAlignmentAttribute: Sendable {}

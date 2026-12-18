// DeveloperToolsSupport: the framework Xcode's tools use within apps. It
// holds the resources asset catalogs generate symbols for, the items an app
// offers Xcode's library, previews and design-time values. Nothing here does
// anything at run time except resources, which keep their name and bundle
// for UI frameworks to read, and design-time values, which return their
// fallbacks.

public import CoreGraphics
public import Foundation

// MARK: - Design-time values

/// Returns the fallback for a Boolean-literal design-time value.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeBoolean<T>(_ key: String, fallback: T) -> T where T: ExpressibleByBooleanLiteral {
    fallback
}

/// Returns the fallback for a floating-point design-time value.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeFloat<T>(_ key: String, fallback: T) -> T where T: ExpressibleByFloatLiteral {
    fallback
}

/// Returns the fallback for an integer design-time value.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeInteger<T>(_ key: String, fallback: T) -> T where T: ExpressibleByIntegerLiteral {
    fallback
}

/// Returns the fallback for a string-literal design-time value.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeString<T>(_ key: String, fallback: T) -> T where T: ExpressibleByStringLiteral {
    fallback
}

/// Returns the fallback for a character-literal design-time value.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeString<T>(_ key: String, fallback: T) -> T where T: ExpressibleByExtendedGraphemeClusterLiteral {
    fallback
}

/// Returns the fallback for a Unicode scalar design-time value.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeString(_ key: String, fallback: Unicode.Scalar) -> Unicode.Scalar {
    fallback
}

/// Accepts design-time updates from Xcode; nothing applies them at run time.
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
public func __designTimeApplyIncrementalValues(_ updates: [[String: any Sendable]]) {}

// MARK: - Library content

/// A view or modifier an app offers Xcode's library.
@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
public struct LibraryItem {
    /// The library's section for an item.
    public struct Category {
        var name: String

        /// A visual effect.
        public static let effect = Category(name: "effect")
        /// A layout container.
        public static let layout = Category(name: "layout")
        /// An interactive control.
        public static let control = Category(name: "control")
        /// Anything that fits no other section.
        public static let other = Category(name: "other")
    }

    var title: String?
    var category: Category

    /// Creates an item from a code snippet, which is never evaluated here.
    public init<SnippetExpressionType>(
        _ snippet: @autoclosure () -> SnippetExpressionType,
        visible: Bool = true,
        title: String? = nil,
        category: LibraryItem.Category = .other,
        matchingSignature: String? = nil
    ) {
        self.title = title
        self.category = category
    }
}

/// Builds an array of library items.
@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
@resultBuilder
public struct LibraryContentBuilder {
    /// Joins the arrays of items into one.
    public static func buildBlock(_ segments: [LibraryItem]...) -> [LibraryItem] {
        segments.flatMap { $0 }
    }

    /// Wraps a single item in an array.
    public static func buildExpression(_ item: LibraryItem) -> [LibraryItem] {
        [item]
    }

    /// Passes an array of items through.
    public static func buildExpression(_ items: [LibraryItem]) -> [LibraryItem] {
        items
    }
}

/// A source of views and modifiers for Xcode's library.
@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
public protocol LibraryContentProvider {
    /// The type whose modifiers the provider describes.
    associatedtype ModifierBase = Any

    /// The views the provider adds to the library.
    @LibraryContentBuilder
    var views: [LibraryItem] { get }

    /// The modifiers the provider adds to the library.
    @LibraryContentBuilder
    func modifiers(base: ModifierBase) -> [LibraryItem]
}

@available(iOS 14.0, macOS 11.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
extension LibraryContentProvider {
    /// No views, unless the provider supplies some.
    public var views: [LibraryItem] { [] }

    /// No modifiers, unless the provider supplies some.
    public func modifiers(base: ModifierBase) -> [LibraryItem] { [] }
}

// MARK: - Previews

/// A preview, which Xcode shows; never made at run time.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@MainActor
public struct Preview {}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension Preview: Sendable {}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension Preview {
    /// Marks the traits that apply to a view preview.
    public enum ViewTraits {}
}

/// The arguments a preview is given, which is never made at run time.
@available(iOS 26.0, macOS 27.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
public struct PreviewArguments<T> {}

@available(*, unavailable)
extension PreviewArguments: Sendable {}

@available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
/// Builds the body of a preview from one content value.
@resultBuilder
public struct PreviewBodyBuilder<Content> {
    /// Returns the single content value as the body.
    public static func buildBlock(_ content: Content) -> Content { content }
}

@available(*, unavailable)
extension PreviewBodyBuilder: Sendable {}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
/// Builds the body of a preview the preview macro writes.
@resultBuilder
public struct PreviewMacroBodyBuilder<Content> {
    /// Returns the single content value as the body.
    public static func buildBlock(_ content: Content) -> Content { content }
}

@available(*, unavailable)
extension PreviewMacroBodyBuilder: Sendable {}

/// A type the preview macro generates, which Xcode finds previews by.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public protocol PreviewRegistry {
    /// The file that holds the preview.
    static var fileID: String { get }
    /// The line the preview starts on.
    static var line: Int { get }
    /// The column the preview starts at.
    static var column: Int { get }
    /// Makes the preview, or throws when it cannot be made.
    @MainActor static func makePreview() throws -> Preview
    /// A preview made without the throwing entry point; not called.
    @available(*, deprecated, message: "This method is not called. Please implement makePreview() instead.")
    static var preview: Preview { get }
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension PreviewRegistry {
    /// A new empty preview.
    public static var preview: Preview {
        MainActor.assumeIsolated { Preview() }
    }
}

/// An error a preview throws when it can't be made.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public struct PreviewUnavailable: Error {
    /// Creates the error.
    public init() {}
}

/// A trait of a preview, such as its layout.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@MainActor
public struct PreviewTrait<T> {
    /// Combines traits into one; none of them has an effect here.
    @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public init(_ traits: PreviewTrait<T>...) {}

    init() {}
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension PreviewTrait: Sendable {}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension PreviewTrait where T == Preview.ViewTraits {
    /// The trait for Assistive Access.
    @available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public static var assistiveAccess: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
    /// The trait for the default layout.
    public static var defaultLayout: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
    /// The trait that sizes the preview to its content.
    public static var sizeThatFitsLayout: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
    /// The trait for a fixed-size layout.
    public static func fixedLayout(width: CGFloat, height: CGFloat) -> PreviewTrait<T> { PreviewTrait() }
    /// The trait for portrait orientation.
    public static var portrait: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
    /// The trait for landscape orientation, rotated left.
    public static var landscapeLeft: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
    /// The trait for landscape orientation, rotated right.
    public static var landscapeRight: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
    /// The trait for upside-down portrait orientation.
    public static var portraitUpsideDown: PreviewTrait<Preview.ViewTraits> { PreviewTrait() }
}

/// The size constraint for a preview.
@available(iOS 13.0, macCatalyst 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
@_originallyDefinedIn(module: "SwiftUI", iOS 17.0)
@_originallyDefinedIn(module: "SwiftUI", macCatalyst 17.0)
@_originallyDefinedIn(module: "SwiftUI", macOS 14.0)
@_originallyDefinedIn(module: "SwiftUI", tvOS 17.0)
@_originallyDefinedIn(module: "SwiftUI", watchOS 10.0)
public enum PreviewLayout: Sendable {
    /// The size of the device.
    case device
    /// The size the content asks for.
    case sizeThatFits
    /// A fixed width and height.
    case fixed(width: CGFloat, height: CGFloat)
    /// A fixed width, height and depth.
    @available(iOS, unavailable)
    case fixed3D(width: CGFloat, height: CGFloat, depth: CGFloat)
}

// MARK: - Resources

/// A color in an asset catalog, by name.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public struct ColorResource: Hashable, Sendable {
    /// The name of the resource in its catalog.
    @_spi(Resources) public let name: String
    /// The bundle that holds the catalog.
    @_spi(Resources) public let bundle: Bundle

    /// Refers to the resource called `name` in `bundle`.
    public init(name: String, bundle: Bundle) {
        self.name = name
        self.bundle = bundle
    }
}

/// An image in an asset catalog, by name.
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
public struct ImageResource: Hashable, Sendable {
    /// The name of the resource in its catalog.
    @_spi(Resources) public let name: String
    /// The bundle that holds the catalog.
    @_spi(Resources) public let bundle: Bundle

    /// Refers to the resource called `name` in `bundle`.
    public init(name: String, bundle: Bundle) {
        self.name = name
        self.bundle = bundle
    }
}

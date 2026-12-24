// Map content: what a Map shows over its tiles. Content resolves to a list
// of items (annotations and the user's location), read through the
// content's body unless it is one of the primitive kinds here, which list
// their items themselves. The graph-making requirements are there for the
// ABI; maps read the items instead.

public import CoreLocation
public import MapKit
public import SwiftUI

// MARK: - MapContent

/// A type that represents parts of a map: annotations, markers, overlays.
@preconcurrency
@MainActor
public protocol MapContent {
    associatedtype Body: MapContent

    @MapContentBuilder
    @MainActor
    @preconcurrency
    var body: Body { get }

    @MainActor
    @preconcurrency
    static func _makeMapContent(content: _GraphValue<Self>, inputs: _MapContentInputs) -> _MapContentOutputs

    @MainActor
    @preconcurrency
    static func _mapContentCount(inputs: _MapContentInputs) -> Int?
}

/// Inputs for making map content; maps read content's items directly.
public struct _MapContentInputs {}

/// Outputs of making map content.
public struct _MapContentOutputs {}

extension MapContent {
    /// Hook the map-content system calls to build this content; the map here reads values directly, so it produces nothing.
    @MainActor
    @preconcurrency
    public static func _makeMapContent(content: _GraphValue<Self>, inputs: _MapContentInputs) -> _MapContentOutputs {
        _MapContentOutputs()
    }

    /// The number of items this content contributes, when known up front.
    @MainActor
    @preconcurrency
    public static func _mapContentCount(inputs: _MapContentInputs) -> Int? {
        nil
    }
}

extension MapContent where Body == Never {
    /// The view or content this type presents.
    public var body: Never {
        preconditionFailure("\(Self.self) is primitive map content")
    }
}

extension Never {
    /// The content type; there is none.
    public typealias MapContentValue = Never
}

extension Never: MapContent {
    /// The number of items this content contributes, when known up front.
    @MainActor
    @preconcurrency
    public static func _mapContentCount(inputs: _MapContentInputs) -> Int? { 0 }
}

// MARK: - Resolving content

/// One thing a map shows over its tiles.
enum MapItem {
    /// A view at a coordinate, its anchor point there, with a title under
    /// it.
    case annotation(coordinate: CLLocationCoordinate2D, anchor: UnitPoint, content: AnyView, label: AnyView?)
    /// A view at the user's location.
    case userLocation(anchor: UnitPoint, content: AnyView)
}

/// Content that lists its items itself.
@MainActor
protocol PrimitiveMapContent {
    var mapItems: [MapItem] { get }
}

extension MapContent {
    /// The items this content shows, through its body when it isn't
    /// primitive.
    @MainActor
    var mapItems: [MapItem] {
        if let primitive = self as? PrimitiveMapContent {
            return primitive.mapItems
        }
        if Body.self == Never.self {
            return []
        }
        return body.mapItems
    }
}

/// The items of content of any type, as tuples and optionals hold it.
@MainActor
func resolvedMapItems(of value: Any) -> [MapItem] {
    if let content = value as? any MapContent {
        return content.mapItems
    }
    return []
}

// MARK: - Builder and its content

/// Constructs map content from multi-expression closures.
@resultBuilder
public struct MapContentBuilder {
    /// Passes a single map content value through the builder.
    @_alwaysEmitIntoClient
    public static func buildExpression<Content>(_ content: Content) -> Content where Content: MapContent {
        content
    }

    /// Combines the contents of a builder block.
    @_alwaysEmitIntoClient
    public static func buildBlock() -> EmptyMapContent {
        EmptyMapContent()
    }

    /// Passes a lone content of a builder block through.
    @_alwaysEmitIntoClient
    public static func buildBlock<C>(_ content: C) -> C where C: MapContent {
        content
    }

    /// Supports an optional content in a builder.
    @_alwaysEmitIntoClient
    public static func buildIf<Content>(_ content: Content?) -> Content? where Content: MapContent {
        content
    }

    /// Combines the contents of a builder block into a tuple.
    @_disfavoredOverload
    @_alwaysEmitIntoClient
    public static func buildBlock<each Content>(_ content: repeat each Content) -> TupleMapContent<(repeat each Content)>
    where repeat each Content: MapContent {
        TupleMapContent((repeat each content))
    }
}

/// Map content with no items.
@preconcurrency
@MainActor
public struct EmptyMapContent: MapContent, PrimitiveMapContent {
    /// This type has no body of its own; the map reads it directly.
    public typealias Body = Never

    /// Creates the content.
    @preconcurrency
    @MainActor
    public init() {}

    /// Hook the map-content system calls to build this content; the map here reads values directly, so it produces nothing.
    @MainActor
    @preconcurrency
    public static func _makeMapContent(content: _GraphValue<EmptyMapContent>, inputs: _MapContentInputs) -> _MapContentOutputs {
        _MapContentOutputs()
    }

    var mapItems: [MapItem] { [] }
}

/// Several pieces of map content, as the builder makes them: a tuple of
/// them, read by reflection.
@frozen
@preconcurrency
@MainActor
public struct TupleMapContent<T>: MapContent, PrimitiveMapContent {
    /// This type has no body of its own; the map reads it directly.
    public typealias Body = Never

    /// The wrapped value.
    @MainActor
    @preconcurrency
    public var value: T

    @inlinable
    @MainActor
    @preconcurrency
    init(_ value: T) {
        self.value = value
    }

    /// Hook the map-content system calls to build this content; the map here reads values directly, so it produces nothing.
    @MainActor
    @preconcurrency
    public static func _makeMapContent(content: _GraphValue<TupleMapContent<T>>, inputs: _MapContentInputs) -> _MapContentOutputs {
        _MapContentOutputs()
    }

    /// The number of items this content contributes, when known up front.
    @MainActor
    @preconcurrency
    public static func _mapContentCount(inputs: _MapContentInputs) -> Int? {
        nil
    }

    var mapItems: [MapItem] {
        let children = Mirror(reflecting: value).children
        if children.isEmpty {
            return resolvedMapItems(of: value)
        }
        return children.flatMap { resolvedMapItems(of: $0.value) }
    }
}

extension Optional: MapContent where Wrapped: MapContent {
    /// This type has no body of its own; the map reads it directly.
    public typealias Body = Never
}

extension Optional: PrimitiveMapContent where Wrapped: MapContent {
    var mapItems: [MapItem] {
        self?.mapItems ?? []
    }
}

// MARK: - ForEach

extension ForEach: MapContent where Content: MapContent {
    /// This type has no body of its own; the map reads it directly.
    public typealias Body = Never

    /// Hook the map-content system calls to build this content; the map here reads values directly, so it produces nothing.
    @MainActor
    @preconcurrency
    public static func _makeMapContent(content: _GraphValue<ForEach<Data, ID, Content>>, inputs: _MapContentInputs) -> _MapContentOutputs {
        _MapContentOutputs()
    }
}

extension ForEach: PrimitiveMapContent where Content: MapContent {
    var mapItems: [MapItem] {
        data.flatMap { content($0).mapItems }
    }
}

// ForEach has no public initializer for content other than views, so these
// build it through SwiftUI's package initializer, which takes how each
// element's ID is made: this module is built in SwiftUI's package
// (Scripts/build-swiftui-overlay.sh) for that.
extension ForEach where Content: MapContent {
    /// Map content made for each element of an identifiable collection, each identified by its `id`.
    @MainActor
    public init(_ data: Data, @MapContentBuilder content: @escaping (Data.Element) -> Content)
    where ID == Data.Element.ID, Data.Element: Identifiable {
        self.init(data, idGenerator: .keyPath(\.id), content: content)
    }

    /// Map content made for each element of a collection, each identified by the value at a key path.
    @MainActor
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @MapContentBuilder content: @escaping (Data.Element) -> Content) {
        self.init(data, idGenerator: .keyPath(id), content: content)
    }

    /// Map content made for each integer of a range that doesn't change, each identified by its offset.
    @_semantics("swiftui.requires_constant_range")
    @MainActor
    public init(_ data: Range<Int>, @MapContentBuilder content: @escaping (Int) -> Content)
    where Data == Range<Int>, ID == Int {
        self.init(data, idGenerator: .offset, content: content)
    }
}

// MARK: - DynamicMapContent

/// Map content made from a collection of data, one piece for each element.
@preconcurrency
@MainActor
public protocol DynamicMapContent: MapContent {
    /// The type of the collection the content is made from.
    associatedtype Data: Collection

    /// The collection the content is made from.
    var data: Data { get }
}

extension ForEach: DynamicMapContent where Content: MapContent {}

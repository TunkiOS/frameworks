import CoreGraphics
import Foundation
import simd

// Swift conveniences of GameplayKit: building paths and polygon obstacles
// from Swift arrays of points, and type-based lookups on entities and state
// machines. Each forwards to an Objective-C method the headers import under
// a double-underscore name.

@available(macOS 10.11, *)
extension GKPath {
    /// Creates a path through 2D points, with the given width and whether
    /// the last point connects back to the first.
    public convenience init(points: [SIMD2<Float>], radius: Float, cyclical: Bool) {
        var buffer = points
        self.init(__points: &buffer, count: buffer.count, radius: radius, cyclical: cyclical)
    }
}

@available(macOS 10.12, *)
extension GKPath {
    /// Creates a path through 3D points, with the given width and whether
    /// the last point connects back to the first.
    public convenience init(points: [SIMD3<Float>], radius: Float, cyclical: Bool) {
        var buffer = points
        self.init(__float3Points: &buffer, count: buffer.count, radius: radius, cyclical: cyclical)
    }
}

@available(macOS 10.11, *)
extension GKPolygonObstacle {
    /// Creates a polygon obstacle whose outline is the given 2D points.
    public convenience init(points: [SIMD2<Float>]) {
        var buffer = points
        self.init(__points: &buffer, count: buffer.count)
    }
}

@available(macOS 10.11, *)
extension GKEntity {
    /// Returns the entity's component of the given class, or `nil` if it
    /// has none.
    public func component<ComponentType>(ofType componentClass: ComponentType.Type) -> ComponentType? where ComponentType: GKComponent {
        __component(for: componentClass) as? ComponentType
    }

    /// Removes the entity's component of the given class, if it has one.
    public func removeComponent<ComponentType>(ofType componentClass: ComponentType.Type) where ComponentType: GKComponent {
        __removeComponent(for: componentClass)
    }
}

// The one-method Objective-C interface used to reach `stateForClass:`,
// which the header marks unavailable to Swift.
@objc private protocol StateLookup {
    @objc(stateForClass:) func state(forClass stateClass: AnyClass) -> GKState?
}

@available(macOS 10.11, *)
extension GKStateMachine {
    /// Returns the machine's state of the given class, or `nil` if it has
    /// none.
    public func state<StateType>(forClass stateClass: StateType.Type) -> StateType? where StateType: GKState {
        unsafeBitCast(self, to: StateLookup.self).state(forClass: stateClass) as? StateType
    }
}

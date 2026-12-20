import SpriteCore
import SpritePhysics

/// Whether a point is in a region, with SpriteKit's treatment of edges.
///
/// QUIRK: a circle region includes its rim while a rectangle region leaves its edges out.
/// Observed by calling `SKRegion.contains(_:)` on a radius-10 circle and a 20 by 10 rectangle
/// at points on and just past their edges, on macOS 27.0.1. Pinned by
/// `regionsTreatEdgesAsSpriteKitDoes`.
public enum PhysicsRegionMath {
    /// Whether `point`, in the region's own coordinates, is inside `region`.
    public static func contains(_ region: PhysicsFieldRegion, _ point: Vector2) -> Bool {
        switch region {
        case .infinite:
            return true
        case let .circle(radius):
            return point.x * point.x + point.y * point.y <= radius * radius
        case let .rectangle(size):
            return abs(point.x) < size.x / 2 && abs(point.y) < size.y / 2
        case .path:
            return region.contains(point)
        case let .inverse(inner):
            return !contains(inner, point)
        case let .union(a, b):
            return contains(a, point) || contains(b, point)
        case let .intersection(a, b):
            return contains(a, point) && contains(b, point)
        case let .difference(a, b):
            return contains(a, point) && !contains(b, point)
        }
    }

    /// The region that holds nothing, which a plain `SKRegion` starts as.
    ///
    /// QUIRK: `SKRegion().contains(_:)` is false everywhere (observed on macOS 27.0.1; pinned by
    /// `regionsCombineByTheirMembers`).
    public static let empty: PhysicsFieldRegion = .inverse(.infinite)
}

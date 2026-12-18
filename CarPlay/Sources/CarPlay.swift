// Swift conveniences for CarPlay: array-typed views of the coordinate
// lists that waypoints and route segments expose as C pointers. The
// getters are emitted into the calling program, so the library itself
// only carries the properties' descriptors.

@available(iOS 26.4, *)
extension CPNavigationWaypoint {
    /// The coordinates at which the waypoint can be entered, as an array.
    @_alwaysEmitIntoClient
    public var entryPoints: [CPLocationCoordinate3D] {
        Array(UnsafeBufferPointer(start: __entryPoints, count: __entryPointsCount))
    }
}

@available(iOS 26.4, *)
extension CPRouteSegment {
    /// The coordinates that trace this segment of a route, as an array.
    @_alwaysEmitIntoClient
    public var coordinates: [CPLocationCoordinate3D] {
        Array(UnsafeBufferPointer(start: __coordinates, count: __coordinatesCount))
    }
}

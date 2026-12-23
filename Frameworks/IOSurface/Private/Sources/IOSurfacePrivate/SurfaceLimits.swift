/// What the properties of surfaces are rounded to, and how large they can be.
public enum SurfaceLimits {
    static let rowAlignment = 128

    static func roundUp(_ value: Int, to alignment: Int) -> Int { (value + alignment - 1) / alignment * alignment }

    /// What a property has to be a multiple of. 1 for one that has no such rule, or isn't known.
    public static func alignment(of property: String, pageSize: Int) -> Int {
        switch property {
        case "IOSurfaceBytesPerRow", "IOSurfacePlaneBytesPerRow": rowAlignment
        case "IOSurfaceOffset", "IOSurfacePlaneOffset", "IOSurfacePlaneBase": pageSize
        default: 1
        }
    }

    /// The largest value of a property. 0 if there is no limit, or none is known.
    public static func maximum(of property: String) -> Int {
        switch property {
        case "IOSurfaceWidth", "IOSurfaceHeight", "IOSurfacePlaneWidth", "IOSurfacePlaneHeight": 0x4000
        case "IOSurfaceBytesPerRow", "IOSurfacePlaneBytesPerRow": 0x8000
        default: 0
        }
    }

    /// A value rounded up to what its property has to be a multiple of.
    public static func align(_ value: Int, for property: String, pageSize: Int) -> Int {
        let alignment = alignment(of: property, pageSize: pageSize)
        guard value > 0, value <= Int.max - alignment else { return value }
        return roundUp(value, to: alignment)
    }
}

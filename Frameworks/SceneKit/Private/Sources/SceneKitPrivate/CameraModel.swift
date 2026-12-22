import Foundation

/// What a camera sees, and the matrix that projects it.
public struct CameraModel: Equatable, Sendable {

    public var fieldOfView = 60.0

    /// Whether the field of view and the orthographic scale are across the view, not up it.
    public var isHorizontal = false
    public var sensorHeight = 24.0
    public var zNear = 1.0
    public var zFar = 100.0
    public var isOrthographic = false
    public var orthographicScale = 1.0

    public init() {}

    /// The length of the lens that sees the field of view on the sensor, in millimeters.
    public var focalLength: Double {
        get { sensorHeight / 2 / tan(fieldOfView * .pi / 360) }
        set { fieldOfView = 2 * atan(sensorHeight / 2 / newValue) * 180 / .pi }
    }

    /// The projection, as rows of a matrix that multiplies row vectors, for a view of a width over a height.
    public func projection(aspectRatio: Double) -> [Double] {
        let depth = zNear - zFar
        if isOrthographic {
            let size = 1 / orthographicScale
            let x = isHorizontal ? size : size / aspectRatio
            let y = isHorizontal ? size * aspectRatio : size
            return [x, 0, 0, 0, 0, y, 0, 0, 0, 0, 2 / depth, 0, 0, 0, (zFar + zNear) / depth, 1]
        }
        let size = 1 / tan(fieldOfView * .pi / 360)
        let x = isHorizontal ? size : size / aspectRatio
        let y = isHorizontal ? size * aspectRatio : size
        return [x, 0, 0, 0, 0, y, 0, 0, 0, 0, (zFar + zNear) / depth, -1, 0, 0, 2 * zFar * zNear / depth, 0]
    }
}

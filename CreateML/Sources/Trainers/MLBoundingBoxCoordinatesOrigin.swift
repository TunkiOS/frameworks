// MLBoundingBoxCoordinatesOrigin: how an object detector's annotations give their boxes.

import CoreML
import Foundation

/// A bounding box coordinates origin enumeration.
@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public enum MLBoundingBoxCoordinatesOrigin : Sendable {
    /// The top left case.
    case topLeft
    /// The bottom left case.
    case bottomLeft
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLBoundingBoxCoordinatesOrigin : Equatable {}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLBoundingBoxCoordinatesOrigin : Hashable {}

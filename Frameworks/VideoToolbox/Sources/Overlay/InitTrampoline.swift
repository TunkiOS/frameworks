import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// Lets a Core Foundation type have initializers that return an object made elsewhere.
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public protocol _VTInitTrampoline<T> {
  /// The type that is made.
  associatedtype T : AnyObject
  /// The object itself, as the result of an initializer.
  init(referencing: Self.T)
}

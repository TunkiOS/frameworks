// The module's interface lists the protocol and not what gives each Core Media type its requirement.

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
extension _CMInitTrampoline {
  /// Makes the initializer's result the object given, which is of the conforming type.
  public init(referencing object: Self.T) {
    self = object as! Self
  }
}

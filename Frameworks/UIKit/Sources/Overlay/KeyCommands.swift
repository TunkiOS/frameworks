import Foundation

@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UIKeyCommand {
  // Each initializer makes an empty key command, gives it its keys and title through the same
  // configuration the class factories use, then sets its other values.
  /// A key command of a title, picture, action, key and modifier keys.
  @available(iOS 13.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, action: ObjectiveC.Selector, input: Swift.String, modifierFlags: UIKeyModifierFlags = [], propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) {
    self.init()
    _compatConfigure(title: title, image: image, action: action, input: input, modifierFlags: modifierFlags, propertyList: propertyList, alternates: alternates)
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
  }
  /// A key command that also has a subtitle, a picture for its selected state and a say in when its picture shows.
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, action: ObjectiveC.Selector, input: Swift.String, modifierFlags: UIKeyModifierFlags = [], propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) {
    // Configured directly: calling the shorter initializer resolves back to this one.
    self.init()
    _compatConfigure(title: title, image: image, action: action, input: input, modifierFlags: modifierFlags, propertyList: propertyList, alternates: alternates)
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes = attributes
    self.state = state
    self.subtitle = subtitle
    self.selectedImage = selectedImage
    self.preferredImageVisibility = preferredImageVisibility
  }
}

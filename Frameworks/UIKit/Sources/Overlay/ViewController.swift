// View controllers in Swift: properties that load the view, the content
// scroll view, the content-unavailable configuration, and presentation
// transitions.
import Foundation
import ObjectiveC

extension UIViewController {
  /// A controller property that loads the view before it is read, for values
  /// the controller sets as its view loads.
  @available(swift 5.1)
  @available(iOS 16.4, tvOS 16.4, *)
  @propertyWrapper public struct ViewLoading<Value> {
    @available(*, unavailable, message: "@UIViewController.ViewLoading can only be used on subclasses of UIViewController")
    public var wrappedValue: Value {
    get { fatalError("@UIViewController.ViewLoading can only be used on subclasses of UIViewController") }
    set { fatalError("@UIViewController.ViewLoading can only be used on subclasses of UIViewController") }
  }
    /// The value; nil until one is set.
    var _value: Value?
    /// A property with no value yet.
    public init() {}
    /// A property with a starting value.
    public init(wrappedValue: Value) { _value = wrappedValue }
    /// Reading loads the controller's view first, then gives the value, which
    /// must have been set by then; setting does not load the view.
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, UIViewController.ViewLoading<Value>>) -> Value where EnclosingSelf : UIViewController {
    get {
      MainActor.assumeIsolated { observed.loadViewIfNeeded() }
      guard let value = observed[keyPath: storageKeyPath]._value else {
        fatalError("\(type(of: observed)).\(wrappedKeyPath) was read after its view loaded, but has no value")
      }
      return value
    }
    set { observed[keyPath: storageKeyPath]._value = newValue }
  }
  }
}

extension UIViewController {
  /// Sets the scroll view that bars follow, for every edge.
  @available(iOS 15.0, tvOS 15.0, *)
  @_Concurrency.MainActor @preconcurrency public func setContentScrollView(_ scrollView: UIScrollView?) { setContentScrollView(scrollView, for: .all) }
}

/// What a cell shows can show over a controller's view too.
extension StoredContent: UnavailableContent {}

/// The Swift content-unavailable configuration a controller was given, and
/// the Objective-C object it was handed on as.
private final class _UIUnavailableRecord {
  let value: any UIContentConfiguration
  let object: AnyObject?
  init(value: any UIContentConfiguration, object: AnyObject?) {
    self.value = value
    self.object = object
  }
  nonisolated(unsafe) static var key: UInt8 = 0
}

@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIViewController {
  /// The configuration shown when there is no content; none until set.
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentUnavailableConfiguration: (any UIKit.UIContentConfiguration)? {
    get {
      let object = value(forKey: "contentUnavailableConfiguration") as AnyObject?
      if let record = objc_getAssociatedObject(self, &_UIUnavailableRecord.key) as? _UIUnavailableRecord, record.object === object {
        return record.value
      }
      if let unavailable = object as? __UIContentUnavailableConfiguration { return UIContentUnavailableConfiguration(_object: unavailable) }
      return (object as? any __UIContentConfiguration).flatMap { StoredContent.from(objc: $0)?.swiftValue }
    }
    set {
      let object: AnyObject?
      if let unavailable = newValue as? UIContentUnavailableConfiguration {
        object = unavailable._object
      } else {
        object = StoredContent.from(swift: newValue)?.objcValue
      }
      // What Objective-C is told may be nothing, so the value itself is what shows.
      isSettingUnavailableContent = true
      setValue(object, forKey: "contentUnavailableConfiguration")
      isSettingUnavailableContent = false
      let stored = value(forKey: "contentUnavailableConfiguration") as AnyObject?
      let record = newValue.map { _UIUnavailableRecord(value: $0, object: stored) }
      objc_setAssociatedObject(self, &_UIUnavailableRecord.key, record, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
      showUnavailableContent(StoredContent.from(swift: newValue))
    }
  }
  /// The state the configuration is updated for: the controller's traits.
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedContentUnavailableConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var contentUnavailableConfigurationState: UIKit.UIContentUnavailableConfigurationState {
    @objc get {
      var state = UIContentUnavailableConfigurationState(traitCollection: traitCollection)
      state.searchText = _compatUnavailableSearchText
      return state
    }
  }
  /// Updates the configuration for a state; does nothing unless a subclass
  /// overrides it or the Objective-C method.
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateContentUnavailableConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateContentUnavailableConfiguration(using state: UIKit.UIContentUnavailableConfigurationState) {
    updateContentUnavailableConfiguration(using: state._bridgeToObjectiveC())
  }
}

@available(iOS 18.0, *)
extension UIViewController.Transition {
  /// A zoom from the view the block gives, or from the middle of the screen when it gives none.
  @available(iOS 18.0, *)
  public static func zoom(options: UIViewController.Transition.ZoomOptions? = nil, sourceViewProvider: @escaping (_ context: UIViewController.Transition.ZoomSourceViewProviderContext) -> UIView?) -> Self {
    __zoom(with: options, sourceViewProvider: sourceViewProvider) as! Self
  }
  /// A zoom from the bar button the block gives.
  @available(iOS 26.0, *)
  public static func zoom(options: UIViewController.Transition.ZoomOptions? = nil, sourceBarButtonItemProvider: @escaping (_ context: UIViewController.Transition.ZoomSourceViewProviderContext) -> UIBarButtonItem?) -> Self {
    __zoom(with: options, sourceBarButtonItemProvider: sourceBarButtonItemProvider) as! Self
  }
  /// A slide up from the bottom.
  @available(iOS 18.0, *)
  public static var coverVertical: Self {
    get { __coverVertical() as! Self }
  }
  /// A flip about the vertical axis.
  @available(iOS 18.0, *)
  public static var flipHorizontal: Self {
    get { __flipHorizontal() as! Self }
  }
  /// A fade.
  @available(iOS 18.0, *)
  public static var crossDissolve: Self {
    get { __crossDissolve() as! Self }
  }
  /// A page curl.
  @available(iOS 18.0, *)
  public static var partialCurl: Self {
    get { __partialCurl() as! Self }
  }
}

@available(iOS 18.0, *)
extension UIViewController.Transition.ZoomOptions {
  /// The part of the zoomed view that lines up with the source; nil from the
  /// block keeps the whole view.
  ///
  /// QUIRK: reading it gives a block even when none was set, one that answers
  /// nil; observed with a probe on Mac Catalyst 27.0, pinned by runViewControllerOverlayTests.
  @available(iOS 18.0, *)
  public var alignmentRectProvider: ((_ context: UIViewController.Transition.ZoomOptions.AlignmentRectContext) -> CoreFoundation.CGRect?)? {
    get {
      let block = __alignmentRectProvider
      return { context in
        guard let rect = block?(context), !rect.isNull else { return nil }
        return rect
      }
    }
    set { __alignmentRectProvider = newValue.map { provider in { context in provider(context) ?? .null } } }
  }
}

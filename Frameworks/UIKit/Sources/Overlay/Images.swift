// Images in Swift: images from resources, literals and variable symbols, the
// image reader, symbol effects on image views, and symbol content transitions.
import Foundation
import ObjectiveC
import Symbols

@available(iOS 17.0, tvOS 17.0, *)
extension UIImage {
  /// The image a generated asset resource names, from its bundle.
  ///
  /// QUIRK: a resource naming no image stops the program; observed with a
  /// probe on Mac Catalyst 27.0.
  convenience public init(resource: DeveloperToolsSupport.ImageResource) {
    let (name, bundle) = _UIResourceName.parts(of: resource)
    guard let found = UIImage(named: name, in: bundle, compatibleWith: nil) else {
      fatalError("No image named '\(name)' found in asset catalog for \(bundle.bundlePath)")
    }
    self.init()
    record.take(from: found.record)
  }
}

@available(iOS 2.0, *)
extension UIImage : Swift._ExpressibleByImageLiteral {
  /// The image an image literal names, as `init(named:)` finds it.
  ///
  /// QUIRK: a name with no image stops the program; observed with a probe on
  /// Mac Catalyst 27.0, pinned by SwiftOverlayGapTests.
  required convenience public init(imageLiteralResourceName name: Swift.String) {
    guard let found = UIImage(named: name) else { fatalError("No image named '\(name)' found") }
    self.init()
    record.take(from: found.record)
  }
}
/// The type an image literal makes.
public typealias _ImageLiteralType = UIImage

/// The name and bundle an image or color resource holds. They are not public,
/// so they are read through the resource's reflection, which shows them as a
/// named reference with a name and a bundle.
enum _UIResourceName {
  static func parts(of resource: Any) -> (String, Bundle) {
    var name = ""
    var bundle = Bundle.main
    func search(_ value: Any, depth: Int) {
      guard depth < 6 else { return }
      for child in Mirror(reflecting: value).children {
        if child.label == "name", let text = child.value as? String { name = text }
        else if child.label == "bundle", let found = child.value as? Bundle { bundle = found }
        else { search(child.value, depth: depth + 1) }
      }
    }
    search(resource, depth: 0)
    return (name, bundle)
  }
}

@available(iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension UIImage {
  /// How far above the bottom the image's baseline sits, or nil if it has none.
  public var baselineOffsetFromBottom: CoreFoundation.CGFloat? {
    get { record.baseline }
  }
}

@available(iOS 16.0, macCatalyst 16.0, tvOS 16.0, watchOS 9.0, *)
extension UIImage {
  /// The system symbol drawn for a value from 0 to 1, or nil if there is no
  /// such symbol. Every value draws the whole symbol here.
  convenience public init?(systemName name: Swift.String, variableValue: Swift.Double, configuration: UIImage.Configuration? = nil) {
    guard let found = UIImage.image(systemName: name, variableValue: variableValue, configuration: configuration) else { return nil }
    self.init()
    record.take(from: found.record)
  }
  /// The named image drawn for a value from 0 to 1, or nil if there is none.
  convenience public init?(named name: Swift.String, in bundle: Foundation.Bundle? = nil, variableValue: Swift.Double, configuration: UIImage.Configuration? = nil) {
    guard let found = UIImage.image(named: name, in: bundle, variableValue: variableValue, configuration: configuration) else { return nil }
    self.init()
    record.take(from: found.record)
  }
}

@available(iOS 17.0, tvOS 17.0, watchOS 10.0, *)
public struct UIImageReader {
  /// How a reader decodes images.
  public struct Configuration : Swift.Equatable {
    /// Whether an image with high dynamic range keeps it; true by default.
    public var prefersHighDynamicRange: Swift.Bool = true
    /// Whether images are decoded at once, ready to draw; false by default.
    public var preparesImagesForDisplay: Swift.Bool = false
    /// The size images are fitted into, keeping their shape; zero for full size.
    public var preferredThumbnailSize: CoreFoundation.CGSize = .zero
    /// The resolution a vector image is drawn at; zero for the default.
    public var pixelsPerInch: Swift.Double = 0
    /// The default configuration.
    public init() {}
    /// Whether every setting is the same.
    public static func == (a: UIKit.UIImageReader.Configuration, b: UIKit.UIImageReader.Configuration) -> Swift.Bool {
      a.prefersHighDynamicRange == b.prefersHighDynamicRange && a.preparesImagesForDisplay == b.preparesImagesForDisplay
        && a.preferredThumbnailSize == b.preferredThumbnailSize && a.pixelsPerInch == b.pixelsPerInch
    }

    var _object: __UIImageReaderConfiguration {
      let object = __UIImageReaderConfiguration()
      object.prefersHighDynamicRange = prefersHighDynamicRange
      object.preparesImagesForDisplay = preparesImagesForDisplay
      object.preferredThumbnailSize = preferredThumbnailSize
      object.pixelsPerInch = CGFloat(pixelsPerInch)
      return object
    }
  }

  let _object: __UIImageReader

  /// The reader with the default configuration.
  public static let `default`: UIKit.UIImageReader = UIImageReader(configuration: Configuration())
  /// A reader decoding as the configuration says.
  public init(configuration: UIKit.UIImageReader.Configuration) {
    _object = __UIImageReader(configuration: configuration._object)
  }
  /// The configuration the reader was made with.
  public var configuration: UIKit.UIImageReader.Configuration {
    get {
      let object = _object.configuration
      var configuration = Configuration()
      configuration.prefersHighDynamicRange = object.prefersHighDynamicRange
      configuration.preparesImagesForDisplay = object.preparesImagesForDisplay
      configuration.preferredThumbnailSize = object.preferredThumbnailSize
      configuration.pixelsPerInch = Double(object.pixelsPerInch)
      return configuration
    }
  }
  /// The image in a file, or nil if it cannot be read or decoded.
  public func image(contentsOf fileURL: Foundation.URL) -> UIImage? { _object.image(withContentsOfFileURL: fileURL) }
  /// The image the data encodes, or nil if it cannot be decoded.
  public func image(data: Foundation.Data) -> UIImage? { _object.image(with: data) }
  /// The image in a file, read without blocking the caller's actor.
  public func image(contentsOf fileURL: Foundation.URL) async -> UIImage? { await _object.image(withContentsOfFileURL: fileURL) }
  /// The image the data encodes, decoded without blocking the caller's actor.
  public func image(data: Foundation.Data) async -> UIImage? { await _object.image(with: data) }
}

// QUIRK: symbol effects are never drawn, as on a view out of a window: an
// effect that plays once never finishes, so its completion never runs; one
// that plays until removed ends, unfinished, when it is removed, when every
// effect is removed, or when another of its type is added, and the removal's
// own completion runs first, told the effect it was called with; a content
// transition shows the new image and runs no completion. The effects are kept
// in the list the Objective-C methods use, so either language ends the
// other's. Observed with a probe on Mac Catalyst 27.0, pinned by
// runImageAndControlOverlayTests and runImageViewSymbolEffectTests.
@available(iOS 17.0, tvOS 17.0, *)
extension UIImageView {
  /// Adds an effect that plays once.
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) {}
  /// Adds an effect that plays until it is removed.
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) {
    _UISymbolEffects.add(effect, to: self, completion: completion)
  }
  /// Adds an effect that plays once or until it is removed; added here, it plays until removed.
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) {
    _UISymbolEffects.add(effect, to: self, completion: completion)
  }
  /// Removes the oldest effect of the type.
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) {
    _UISymbolEffects.remove(effect, from: self, completion: completion)
  }
  /// Removes the oldest effect of the type.
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) {
    _UISymbolEffects.remove(effect, from: self, completion: completion)
  }
  /// Removes the oldest effect of the type.
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) {
    _UISymbolEffects.remove(effect, from: self, completion: completion)
  }
  /// Removes every effect, each ending unfinished.
  @_Concurrency.MainActor @preconcurrency public func removeAllSymbolEffects(options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) {
    __removeAllSymbolEffects()
  }
  /// Shows a new symbol image at once.
  @_Concurrency.MainActor @preconcurrency public func setSymbolImage(_ image: UIImage, contentTransition: some Symbols.SymbolEffect & Symbols.ContentTransitionSymbolEffect, options: Symbols.SymbolEffectOptions = .default, completion: UIKit.UISymbolEffectCompletion? = nil) {
    self.image = image
  }
}

/// The methods of UIImageView's Objective-C implementation that keep the
/// view's one list of effects.
@objc protocol _UISymbolEffectStore {
  @objc(_addSymbolEffectOfClass:ended:) func _addSymbolEffect(ofClass kind: AnyClass?, ended: (@Sendable () -> Void)?)
  @objc(_removeSymbolEffectOfClass:removed:) func _removeSymbolEffect(ofClass kind: AnyClass?, removed: (@Sendable () -> Void)?)
}

/// Passes Swift effects to the list of effects a view keeps.
@MainActor enum _UISymbolEffects {
  static func store(of view: UIImageView) -> any _UISymbolEffectStore { unsafeBitCast(view, to: (any _UISymbolEffectStore).self) }

  /// The Objective-C class of a Swift effect: NSSymbolPulseEffect for
  /// PulseSymbolEffect, and so on by name.
  static func objectiveCClass(of effect: any Symbols.SymbolEffect) -> AnyClass? {
    let name = String(describing: type(of: effect))
    guard name.hasSuffix("SymbolEffect") else { return nil }
    return NSClassFromString("NSSymbol" + name.dropLast("SymbolEffect".count) + "Effect")
  }

  /// What the list runs, on the main queue, to tell a completion that the
  /// effect ended unfinished.
  static func unfinished(_ effect: any Symbols.SymbolEffect, of view: UIImageView, completion: UISymbolEffectCompletion?) -> (@Sendable () -> Void)? {
    guard let completion else { return nil }
    nonisolated(unsafe) let call = completion
    return { [weak view] in MainActor.assumeIsolated { call(UISymbolEffectCompletionContext(_finished: false, sender: view, effect: effect)) } }
  }

  static func add(_ effect: any Symbols.SymbolEffect, to view: UIImageView, completion: UISymbolEffectCompletion?) {
    store(of: view)._addSymbolEffect(ofClass: objectiveCClass(of: effect), ended: unfinished(effect, of: view, completion: completion))
  }

  static func remove(_ effect: any Symbols.SymbolEffect, from view: UIImageView, completion: UISymbolEffectCompletion?) {
    store(of: view)._removeSymbolEffect(ofClass: objectiveCClass(of: effect), removed: unfinished(effect, of: view, completion: completion))
  }
}

@available(iOS 17.0, tvOS 17.0, *)
@_Concurrency.MainActor public struct UISymbolEffectCompletionContext {
  /// Whether the effect ran to its end rather than being cut short.
  @_Concurrency.MainActor public var isFinished: Swift.Bool {
    get { _finished }
  }
  /// The view or item the effect was on, while it exists.
  @_Concurrency.MainActor weak public var sender: Swift.AnyObject? {
    get { _sender }
  }
  /// The effect that finished.
  @_Concurrency.MainActor public var effect: any Symbols.SymbolEffect {
    get { _effect }
  }

  let _finished: Bool
  weak var _sender: AnyObject?
  let _effect: any Symbols.SymbolEffect

  init(_finished: Bool, sender: AnyObject?, effect: any Symbols.SymbolEffect) {
    self._finished = _finished
    self._sender = sender
    self._effect = effect
  }
}

/// The Swift transition and options a content transition was made with.
final class _UISymbolContentValues: @unchecked Sendable {
  let transition: any Symbols.ContentTransitionSymbolEffect & Symbols.SymbolEffect
  let options: Symbols.SymbolEffectOptions
  init(transition: any Symbols.ContentTransitionSymbolEffect & Symbols.SymbolEffect, options: Symbols.SymbolEffectOptions) {
    self.transition = transition
    self.options = options
  }
  nonisolated(unsafe) static var key: UInt8 = 0
}

@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UISymbolContentTransition {
  var _values: _UISymbolContentValues? { objc_getAssociatedObject(self, &_UISymbolContentValues.key) as? _UISymbolContentValues }

  /// The transition the symbol changes with. One made in Objective-C has no
  /// Swift value here and reads as the replace transition.
  public var contentTransition: any Symbols.ContentTransitionSymbolEffect & Symbols.SymbolEffect {
    get { _values?.transition ?? ReplaceSymbolEffect.replace }
  }
  /// The options of the transition; the default ones unless given.
  public var options: Symbols.SymbolEffectOptions {
    get { _values?.options ?? .default }
  }
  /// A transition with options.
  convenience public init(_ contentTransition: any Symbols.ContentTransitionSymbolEffect & Symbols.SymbolEffect, options: Symbols.SymbolEffectOptions = .default) {
    self.init(_compatTransition: nil, options: nil)
    objc_setAssociatedObject(self, &_UISymbolContentValues.key, _UISymbolContentValues(transition: contentTransition, options: options), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
  }
}

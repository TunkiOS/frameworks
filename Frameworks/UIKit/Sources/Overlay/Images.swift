// Images in Swift: images from resources, literals and variable symbols, the
// image reader, symbol effects on image views, and symbol content transitions.
import Foundation
import ObjectiveC
import Symbols
import UIKitPrivate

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

/// The object a `WrappedObjCImpl` holds, in a box whose sharing tells whether a write must copy.
internal final class ObjCImplWrapper<Impl> : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible where Impl : ObjectiveC.NSObject, Impl : Foundation.NSCopying {
  var impl: Impl
  init(impl: Impl) { self.impl = impl }
  /// The box's type and the object's own description, between angle brackets.
  var description: Swift.String { "<\(type(of: self)) impl: \(impl)>" }
  /// The same as the description.
  var debugDescription: Swift.String { description }
}

/// An Objective-C object kept as a value: copies share it until one of them is written to.
internal struct WrappedObjCImpl<Impl> where Impl : ObjectiveC.NSObject, Impl : Foundation.NSCopying {
  var wrapper: ObjCImplWrapper<Impl>
  init(_ impl: Impl) { wrapper = ObjCImplWrapper(impl: impl) }
  /// The object, to read.
  var impl: Impl { wrapper.impl }
  /// Changes the object, on a copy of it when another value shares it.
  mutating func write(_ change: (Impl) -> Swift.Void) {
    if !isKnownUniquelyReferenced(&wrapper) {
      wrapper = ObjCImplWrapper(impl: wrapper.impl.copy() as! Impl)
    }
    change(wrapper.impl)
  }
}

@available(iOS 17.0, tvOS 17.0, watchOS 10.0, *)
public struct UIImageReader {
  // QUIRK: reflection shows one stored field, `__impl`, a `WrappedObjCImpl` whose `wrapper`
  // boxes the Objective-C configuration, and print shows that box as
  // `<ObjCImplWrapper<UIImageReaderConfiguration> impl: <UIImageReaderConfiguration: 0x…>>`.
  // A write to a value whose box something else holds leaves that box and its object alone.
  // Observed with Mirror, print and dump on Mac Catalyst 27.0, pinned by
  // runImageReaderReflectionTests.
  /// How a reader decodes images.
  public struct Configuration : Swift.Equatable {
    private var __impl = WrappedObjCImpl(__UIImageReaderConfiguration())
    /// Whether an image with high dynamic range keeps it; true by default.
    public var prefersHighDynamicRange: Swift.Bool {
      get { __impl.impl.prefersHighDynamicRange }
      set { __impl.write { $0.prefersHighDynamicRange = newValue } }
    }
    /// Whether images are decoded at once, ready to draw; false by default.
    public var preparesImagesForDisplay: Swift.Bool {
      get { __impl.impl.preparesImagesForDisplay }
      set { __impl.write { $0.preparesImagesForDisplay = newValue } }
    }
    /// The size images are fitted into, keeping their shape; zero for full size.
    public var preferredThumbnailSize: CoreFoundation.CGSize {
      get { __impl.impl.preferredThumbnailSize }
      set { __impl.write { $0.preferredThumbnailSize = newValue } }
    }
    /// The resolution a vector image is drawn at; zero for the default.
    public var pixelsPerInch: Swift.Double {
      get { Swift.Double(__impl.impl.pixelsPerInch) }
      set { __impl.write { $0.pixelsPerInch = CoreFoundation.CGFloat(newValue) } }
    }
    /// The default configuration.
    public init() {}
    /// A configuration around an Objective-C one, which it shares: a write to the value, while
    /// nothing else holds its box, changes that object.
    init(sharing object: __UIImageReaderConfiguration) {
      __impl = WrappedObjCImpl(object)
    }
    /// Whether every setting is the same.
    public static func == (a: UIKit.UIImageReader.Configuration, b: UIKit.UIImageReader.Configuration) -> Swift.Bool {
      a.prefersHighDynamicRange == b.prefersHighDynamicRange && a.preparesImagesForDisplay == b.preparesImagesForDisplay
        && a.preferredThumbnailSize == b.preferredThumbnailSize && a.pixelsPerInch == b.pixelsPerInch
    }

    /// A new Objective-C configuration with the same settings.
    var _object: __UIImageReaderConfiguration { __impl.impl.copy() as! __UIImageReaderConfiguration }
  }

  // QUIRK: a reader is two stored fields: `_config`, an Objective-C configuration of its own
  // copied from the one it is made with, and `_imageOptions`, the decoding options worked out
  // from the settings then (`ImageReaderOptions` lists them) and never again. `configuration`
  // answers a value around `_config` itself in a new box each time, so a write to what it
  // answers changes the reader, every copy of the reader, and what `configuration` has answered
  // and answers later, while a write to a copy of an answer, which shares its box, changes only
  // that copy. A thumbnail size written this way does not change the options: the reader makes
  // thumbnails while both it was made with a size that asks for them and its configuration still
  // has one, to the limit of the first. A size asks for thumbnails unless one of its lengths is
  // zero or below, which a length that is not a number is not; the limit in the options is an
  // unsigned count, nothing when the larger length is not a number and the largest count there
  // is when it is endless. Observed with Mirror, print and by reading 40 by 20 pixel PNG data
  // on Mac Catalyst 27.0, pinned by runImageReaderReflectionTests.
  private let _config: __UIImageReaderConfiguration
  private let _imageOptions: [Swift.AnyHashable: Any]

  /// The reader with the default configuration.
  public static let `default`: UIKit.UIImageReader = UIImageReader(configuration: Configuration())
  /// A reader decoding as the configuration says.
  public init(configuration: UIKit.UIImageReader.Configuration) {
    _config = configuration._object
    let size = _config.preferredThumbnailSize
    let options = ImageReaderOptions.options(prefersHighDynamicRange: _config.prefersHighDynamicRange, preparesImagesForDisplay: _config.preparesImagesForDisplay,
                                             thumbnailWidth: Swift.Double(size.width), thumbnailHeight: Swift.Double(size.height))
    _imageOptions = Swift.Dictionary(uniqueKeysWithValues: options.map { (Swift.AnyHashable($0.key), UIImageReader.bridged($0.value)) })
  }
  /// The reader's configuration. It is the reader's own: a write to the value changes the reader.
  public var configuration: UIKit.UIImageReader.Configuration {
    get { Configuration(sharing: _config) }
  }
  /// The image in a file, or nil if it cannot be read or decoded.
  public func image(contentsOf fileURL: Foundation.URL) -> UIImage? { decoder.image(withContentsOfFileURL: fileURL) }
  /// The image the data encodes, or nil if it cannot be decoded.
  public func image(data: Foundation.Data) -> UIImage? { decoder.image(with: data) }
  /// The image in a file, read without blocking the caller's actor.
  public func image(contentsOf fileURL: Foundation.URL) async -> UIImage? { await decoder.image(withContentsOfFileURL: fileURL) }
  /// The image the data encodes, decoded without blocking the caller's actor.
  public func image(data: Foundation.Data) async -> UIImage? { await decoder.image(with: data) }

  /// An option as the object a decoder takes: a Boolean, a string, an integer or a dictionary.
  private static func bridged(_ option: ImageReaderOption) -> Any {
    switch option {
    case .flag(let on): return Foundation.NSNumber(value: on)
    case .name(let name): return name as Foundation.NSString
    case .pixels(let count): return Foundation.NSNumber(value: count)
    case .flags(let flags): return flags.mapValues { Foundation.NSNumber(value: $0) } as Foundation.NSDictionary
    }
  }

  /// An Objective-C reader that decodes as this one does now: with the configuration's settings
  /// as they are, and the thumbnail limit of the options while the configuration still asks for
  /// thumbnails.
  private var decoder: __UIImageReader {
    let settings = _config.copy() as! __UIImageReaderConfiguration
    var limit: Swift.UInt64?
    if let pixels = _imageOptions[ImageReaderOptions.thumbnailMaxPixelSize] as? Foundation.NSNumber {
      limit = ImageReaderOptions.thumbnailLimit(in: [ImageReaderOptions.thumbnailMaxPixelSize: .pixels(pixels.uint64Value)],
                                                currentWidth: Swift.Double(settings.preferredThumbnailSize.width),
                                                currentHeight: Swift.Double(settings.preferredThumbnailSize.height))
    }
    let side = CoreFoundation.CGFloat(limit ?? 0)
    settings.preferredThumbnailSize = CoreFoundation.CGSize(width: side, height: side)
    return __UIImageReader(configuration: settings)
  }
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

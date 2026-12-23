// Colors in Swift: color literals and colors from asset catalog resources.
import Foundation

@available(iOS 7.0, *)
extension UIColor : Swift._ExpressibleByColorLiteral {
  /// The color a color literal names: its components in the extended sRGB
  /// space, as `init(red:green:blue:alpha:)` takes them, outside 0 to 1 too.
  @nonobjc required convenience public init(_colorLiteralRed red: Swift.Float, green: Swift.Float, blue: Swift.Float, alpha: Swift.Float) {
    self.init(red: CoreFoundation.CGFloat(red), green: CoreFoundation.CGFloat(green), blue: CoreFoundation.CGFloat(blue), alpha: CoreFoundation.CGFloat(alpha))
  }
}
/// The type a color literal makes.
public typealias _ColorLiteralType = UIColor

@available(iOS 17.0, tvOS 17.0, *)
extension UIColor {
  /// The color a generated asset resource names, from its bundle.
  ///
  /// QUIRK: a resource naming no color stops the program; observed with a
  /// probe on Mac Catalyst 27.0, pinned by SwiftOverlayGapTests.
  convenience public init(resource: DeveloperToolsSupport.ColorResource) {
    let (name, bundle) = _UIResourceName.parts(of: resource)
    guard let found = UIColor(named: name, in: bundle, compatibleWith: nil) else {
      fatalError("No color named '\(name)' found in asset catalog for \(bundle.bundlePath)")
    }
    self.init(red: 0, green: 0, blue: 0, alpha: 0)
    parts.take(from: found.parts)
  }
}

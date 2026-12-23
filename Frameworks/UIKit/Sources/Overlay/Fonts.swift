// Fonts in Swift: a font weight as a symbol weight, and the metrics of a
// text style.
import Foundation

extension UIFont.Weight {
  /// The symbol weight closest to this font weight: each of the nine named
  /// font weights gives the symbol weight of the same name, and a weight
  /// between two of them gives the nearer one.
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public func symbolWeight() -> UIImage.SymbolWeight {
    let named: [(UIFont.Weight, UIImage.SymbolWeight)] = [
      (.ultraLight, .ultraLight), (.thin, .thin), (.light, .light), (.regular, .regular),
      (.medium, .medium), (.semibold, .semibold), (.bold, .bold), (.heavy, .heavy), (.black, .black),
    ]
    var best = named[0]
    for candidate in named where abs(candidate.0.rawValue - rawValue) < abs(best.0.rawValue - rawValue) {
      best = candidate
    }
    return best.1
  }
}

extension UIFont.TextStyle {
  /// New metrics that scale lengths as fonts of this style scale.
  @available(iOS 11.0, watchOS 4.0, tvOS 11.0, *)
  public var metrics: UIFontMetrics {
    get { UIFontMetrics(forTextStyle: self) }
  }
}

#if os(macOS)
import CoreText
import Foundation

/// The Core Text font behind a font, for the Objective-C parts that draw or outline glyphs.
extension NSFont {
    @objc(_appKitCoreTextFont) var _appKitCoreTextFont: CTFont { coreTextFont(self) }
}
#endif

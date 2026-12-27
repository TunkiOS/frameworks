// Core Text's alignment from UIKit's. Swift names the C function
// `NSTextAlignmentToCTTextAlignment` this way in the SDK, but the compiler
// imports a C function as a member of another module's type only from Apple's
// SDK, so the overlay declares the initializer over the C function, which is
// private to Swift here (see `UIKit.apinotes`). It is emitted into each
// client, as an imported C function would be, and exports no symbol. The
// opposite conversion, `NSTextAlignment.init(_:)`, is on UIKit's own type and
// comes from the header.
import CoreText
import Foundation

#if !os(macOS)

extension CoreText.CTTextAlignment {
  /// The Core Text alignment that means what a UIKit alignment does. The two enumerations number
  /// center and right the other way round on the iOS ABI, so the number is not simply carried over.
  /// See <https://developer.apple.com/documentation/coretext/cttextalignment/init(_:)>.
  @_alwaysEmitIntoClient
  public init(_ nsTextAlignment: NSTextAlignment) {
    self = __NSTextAlignmentToCTTextAlignment(nsTextAlignment)
  }
}
/// The C name of `CTTextAlignment.init(_:)`; Swift points a caller to that initializer.
@available(swift, obsoleted: 3, renamed: "CTTextAlignment.init(_:)")
@_alwaysEmitIntoClient
public func NSTextAlignmentToCTTextAlignment(_ nsTextAlignment: NSTextAlignment) -> CoreText.CTTextAlignment {
  CoreText.CTTextAlignment(nsTextAlignment)
}
#endif

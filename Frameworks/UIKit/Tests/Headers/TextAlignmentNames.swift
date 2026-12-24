// The Core Text alignment conversions as Swift sees them: initializers of the two types, with the C
// names pointing to them, as with the SDK. Type-checked with -verify against the SDK and against this
// repository's UIKit by Scripts/test-uikit-headers.sh; the diagnostics were recorded from the SDK of
// Mac Catalyst 27.
import CoreText
import UIKit

_ = NSTextAlignmentToCTTextAlignment(.left) // expected-error {{'NSTextAlignmentToCTTextAlignment' has been replaced by 'CTTextAlignment.init(_:)'}}
_ = NSTextAlignmentFromCTTextAlignment(.left) // expected-error {{'NSTextAlignmentFromCTTextAlignment' has been replaced by 'NSTextAlignment.init(_:)'}}
let coreText: CTTextAlignment = CTTextAlignment(NSTextAlignment.center)
let uiKit: NSTextAlignment = NSTextAlignment(CTTextAlignment.center)

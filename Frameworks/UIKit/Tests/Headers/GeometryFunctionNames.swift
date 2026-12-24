// The C names Swift must not see, as with the SDK: the make functions are
// initializers, the orientation and infinite range tests are properties, the
// text forms are members of NSCoder, the equality tests and the pointer
// accessory position are private, and the deprecated constants are
// Objective-C only. Type-checked with -verify against the SDK and against this
// repository's UIKit by Scripts/test-uikit-headers.sh; the diagnostics were
// recorded from the SDK of Mac Catalyst 27.
import UIKit

_ = UIEdgeInsetsMake(1, 2, 3, 4) // expected-error {{has been replaced by 'UIEdgeInsets.init(top:left:bottom:right:)'}}
_ = UIOffsetMake(1, 2) // expected-error {{has been replaced by 'UIOffset.init(horizontal:vertical:)'}}
_ = UIFloatRangeMake(1, 2) // expected-error {{has been replaced by 'UIFloatRange.init(minimum:maximum:)'}}
_ = NSDirectionalEdgeInsetsMake(1, 2, 3, 4) // expected-error {{has been replaced by 'NSDirectionalEdgeInsets.init(top:leading:bottom:trailing:)'}}
_ = UIEdgeInsetsInsetRect(.zero, .zero) // expected-error {{has been replaced by instance method 'CGRect.inset(by:)'}}
_ = UIPointerAccessoryPositionMake(1, 2) // expected-error {{cannot find 'UIPointerAccessoryPositionMake' in scope}}
_ = NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(.zero, .zero) // expected-error {{cannot find 'NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets' in scope}}
_ = UIInterfaceOrientationIsPortrait(.portrait) // expected-error {{has been replaced by property 'UIInterfaceOrientation.isPortrait'}}
_ = UIInterfaceOrientationIsLandscape(.portrait) // expected-error {{has been replaced by property 'UIInterfaceOrientation.isLandscape'}}
_ = UIDeviceOrientationIsPortrait(.portrait) // expected-error {{has been replaced by property 'UIDeviceOrientation.isPortrait'}}
_ = UIDeviceOrientationIsLandscape(.portrait) // expected-error {{has been replaced by property 'UIDeviceOrientation.isLandscape'}}
_ = UIDeviceOrientationIsFlat(.faceUp) // expected-error {{has been replaced by property 'UIDeviceOrientation.isFlat'}}
_ = UIDeviceOrientationIsValidInterfaceOrientation(.portrait) // expected-error {{has been replaced by property 'UIDeviceOrientation.isValidInterfaceOrientation'}}
_ = UIFloatRangeIsInfinite(.zero) // expected-error {{has been replaced by property 'UIFloatRange.isInfinite'}}
_ = NSStringFromCGPoint(.zero) // expected-error {{'NSStringFromCGPoint' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromCGVector(.zero) // expected-error {{'NSStringFromCGVector' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromCGSize(.zero) // expected-error {{'NSStringFromCGSize' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromCGRect(.zero) // expected-error {{'NSStringFromCGRect' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromCGAffineTransform(.identity) // expected-error {{'NSStringFromCGAffineTransform' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromUIEdgeInsets(.zero) // expected-error {{'NSStringFromUIEdgeInsets' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromDirectionalEdgeInsets(.zero) // expected-error {{'NSStringFromDirectionalEdgeInsets' has been replaced by 'NSCoder.string(for:)'}}
_ = NSStringFromUIOffset(.zero) // expected-error {{'NSStringFromUIOffset' has been replaced by 'NSCoder.string(for:)'}}
_ = CGPointFromString("") // expected-error {{'CGPointFromString' has been replaced by 'NSCoder.cgPoint(for:)'}}
_ = CGVectorFromString("") // expected-error {{'CGVectorFromString' has been replaced by 'NSCoder.cgVector(for:)'}}
_ = CGSizeFromString("") // expected-error {{'CGSizeFromString' has been replaced by 'NSCoder.cgSize(for:)'}}
_ = CGRectFromString("") // expected-error {{'CGRectFromString' has been replaced by 'NSCoder.cgRect(for:)'}}
_ = CGAffineTransformFromString("") // expected-error {{'CGAffineTransformFromString' has been replaced by 'NSCoder.cgAffineTransform(for:)'}}
_ = UIEdgeInsetsFromString("") // expected-error {{'UIEdgeInsetsFromString' has been replaced by 'NSCoder.uiEdgeInsets(for:)'}}
_ = NSDirectionalEdgeInsetsFromString("") // expected-error {{'NSDirectionalEdgeInsetsFromString' has been replaced by 'NSCoder.nsDirectionalEdgeInsets(for:)'}}
_ = UIOffsetFromString("") // expected-error {{'UIOffsetFromString' has been replaced by 'NSCoder.uiOffset(for:)'}}
// The Swift names themselves type-check the same way against both.
let _: Bool = UIFloatRange.zero.isInfinite
let _: [String] = [NSCoder.string(for: CGPoint.zero), NSCoder.string(for: CGVector.zero), NSCoder.string(for: CGSize.zero), NSCoder.string(for: CGRect.zero),
                   NSCoder.string(for: CGAffineTransform.identity), NSCoder.string(for: UIEdgeInsets.zero), NSCoder.string(for: NSDirectionalEdgeInsets.zero),
                   NSCoder.string(for: UIOffset.zero)]
let _: CGPoint = NSCoder.cgPoint(for: "")
let _: CGVector = NSCoder.cgVector(for: "")
let _: CGSize = NSCoder.cgSize(for: "")
let _: CGRect = NSCoder.cgRect(for: "")
let _: CGAffineTransform = NSCoder.cgAffineTransform(for: "")
let _: UIEdgeInsets = NSCoder.uiEdgeInsets(for: "")
let _: NSDirectionalEdgeInsets = NSCoder.nsDirectionalEdgeInsets(for: "")
let _: UIOffset = NSCoder.uiOffset(for: "")
_ = NSUnderlinePatternSolid // expected-error {{'NSUnderlinePatternSolid' is unavailable in Swift}}
_ = NSUnderlinePatternDot // expected-error {{'NSUnderlinePatternDot' is unavailable in Swift}}
_ = NSUnderlinePatternDash // expected-error {{'NSUnderlinePatternDash' is unavailable in Swift}}
_ = NSUnderlinePatternDashDot // expected-error {{'NSUnderlinePatternDashDot' is unavailable in Swift}}
_ = NSUnderlinePatternDashDotDot // expected-error {{'NSUnderlinePatternDashDotDot' is unavailable in Swift}}
_ = NSUnderlineByWord // expected-error {{'NSUnderlineByWord' is unavailable in Swift}}
_ = UITextWritingDirectionNatural // expected-error {{'UITextWritingDirectionNatural' is unavailable in Swift}}
_ = UITextWritingDirectionLeftToRight // expected-error {{'UITextWritingDirectionLeftToRight' is unavailable in Swift}}
_ = UITextWritingDirectionRightToLeft // expected-error {{'UITextWritingDirectionRightToLeft' is unavailable in Swift}}

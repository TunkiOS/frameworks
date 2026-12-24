#import <Foundation/Foundation.h>
#import <CoreText/CoreText.h>
#import <UIKit/NSParagraphStyle.h>

NS_ASSUME_NONNULL_BEGIN

/// Core Text's alignment for a UIKit alignment. The two number left, center and right differently.
/// Swift has it as `CTTextAlignment.init(_:)`, which the overlay declares: the type is Core Text's, so
/// the name cannot be given here (see UIKit.apinotes).
FOUNDATION_EXPORT CTTextAlignment NSTextAlignmentToCTTextAlignment(NSTextAlignment nsTextAlignment) API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0)) API_UNAVAILABLE(macos);
/// UIKit's alignment for a Core Text alignment.
FOUNDATION_EXPORT NSTextAlignment NSTextAlignmentFromCTTextAlignment(CTTextAlignment ctTextAlignment) NS_SWIFT_NAME(NSTextAlignment.init(_:)) API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0), visionos(1.0)) API_UNAVAILABLE(macos);

NS_ASSUME_NONNULL_END

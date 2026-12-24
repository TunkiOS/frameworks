#import <UIKit/UIKit.h>

// On the iOS ABI UIKit numbers its alignments left, center, right, justified, natural (0 to 4), and Core
// Text numbers them left, right, center, justified, natural: only center and right trade places. Intel
// Mac Catalyst keeps the macOS numbers, which are Core Text's, so there the numbers pass straight through.
// QUIRK: a value outside both lists comes back unchanged, cut to a byte on the way to Core Text;
// observed by calling both functions on Mac Catalyst 27.0 (arm64, and x86_64 under Rosetta), pinned by
// Tests/TextOverlayTests.swift.
// These are C rather than Swift `@c` functions: with a Swift function bound to the name, Swift programs
// no longer saw the header's `NSTextAlignment.init(_:)`. `CTTextAlignment.init(_:)` is the overlay's
// (Sources/Overlay/TextAlignment.swift), over the first function.

/// The number the other order gives the same alignment: 1 and 2 swap on the iOS ABI; any other number,
/// and every number on Intel Mac Catalyst, stays.
static NSInteger UIKitSwapCenterAndRight(NSInteger value) {
#if TARGET_ABI_USES_IOS_VALUES
    switch (value) {
    case 1: return 2;
    case 2: return 1;
    default: return value;
    }
#else
    return value;
#endif
}

CTTextAlignment NSTextAlignmentToCTTextAlignment(NSTextAlignment nsTextAlignment) {
    return (CTTextAlignment)(uint8_t)UIKitSwapCenterAndRight(nsTextAlignment);
}

NSTextAlignment NSTextAlignmentFromCTTextAlignment(CTTextAlignment ctTextAlignment) {
    return (NSTextAlignment)UIKitSwapCenterAndRight(ctTextAlignment);
}

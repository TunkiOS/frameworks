#import <UIKit/UIKit.h>

// UIKit numbers its alignments left, center, right, justified, natural (0 to 4), and Core Text
// numbers them left, right, center, justified, natural. Only center and right trade places.
// QUIRK: a value outside both lists comes back unchanged, cut to a byte on the way to Core Text;
// observed by calling both functions on Mac Catalyst 27.0, pinned by Tests/TextOverlayTests.swift.
// These are C rather than Swift `@c` functions: with a Swift function bound to the name, Swift programs
// no longer saw the header's `CTTextAlignment.init(_:)`.

/// Swaps 1 and 2, the numbers the two orders give center and right, and keeps any other number.
static NSInteger UIKitSwapCenterAndRight(NSInteger value) {
    switch (value) {
    case 1: return 2;
    case 2: return 1;
    default: return value;
    }
}

CTTextAlignment NSTextAlignmentToCTTextAlignment(NSTextAlignment nsTextAlignment) {
    return (CTTextAlignment)(uint8_t)UIKitSwapCenterAndRight(nsTextAlignment);
}

NSTextAlignment NSTextAlignmentFromCTTextAlignment(CTTextAlignment ctTextAlignment) {
    return (NSTextAlignment)UIKitSwapCenterAndRight(ctTextAlignment);
}

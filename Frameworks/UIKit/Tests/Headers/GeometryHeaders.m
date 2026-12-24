// UIKit's header-only C helpers, as Objective-C reaches them through the
// umbrella header: their values, and the deprecated constants Swift does not
// see. Built against the SDK and against this repository's UIKit by
// Scripts/test-uikit-headers.sh; the expected values were recorded from the
// system's UIKit on Mac Catalyst 27.0. That a single header is enough for what
// it declares is checked by GeometryHeaderAlone.m and
// PointerAccessoryHeaderAlone.m, which import nothing else.
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#import <UIKit/UIKit.h>
#include <stdio.h>

static int failures = 0;

static void check(BOOL condition, const char *message) {
    if (!condition) {
        printf("FAIL: %s\n", message);
        failures++;
    }
}

static void testGeometryHeader(void) {
    UIEdgeInsets insets = UIEdgeInsetsMake(1, 2, 3, 4);
    check(insets.top == 1 && insets.left == 2 && insets.bottom == 3 && insets.right == 4, "UIEdgeInsetsMake");
    CGRect rect = UIEdgeInsetsInsetRect(CGRectMake(0, 0, 10, 10), insets);
    check(CGRectEqualToRect(rect, CGRectMake(2, 1, 4, 6)), "UIEdgeInsetsInsetRect");
    UIOffset offset = UIOffsetMake(1, 2);
    check(UIOffsetEqualToOffset(offset, UIOffsetMake(1, 2)) && !UIOffsetEqualToOffset(offset, UIOffsetMake(2, 1)), "UIOffsetMake and equality");
}

static void testDirectionalEquality(void) {
    NSDirectionalEdgeInsets a = NSDirectionalEdgeInsetsMake(1, 2, 3, 4);
    check(NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, a), "directional insets equal themselves");
    check(!NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, NSDirectionalEdgeInsetsMake(0, 2, 3, 4)), "the top differs");
    check(!NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, NSDirectionalEdgeInsetsMake(1, 0, 3, 4)), "the leading side differs");
    check(!NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, NSDirectionalEdgeInsetsMake(1, 2, 0, 4)), "the bottom differs");
    check(!NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(a, NSDirectionalEdgeInsetsMake(1, 2, 3, 0)), "the trailing side differs");
}

static void testPointerAccessoryHeader(void) {
    UIPointerAccessoryPosition position = UIPointerAccessoryPositionMake(5, 0.5);
    check(position.offset == 5 && position.angle == 0.5, "UIPointerAccessoryPositionMake");
    check([UIPointerAccessory class] != Nil, "UIPointerAccessory");
}

static void testInterfaceIdiom(void) {
    // The system answers 1 (pad) for both on Mac Catalyst 27.0.
    check(UI_USER_INTERFACE_IDIOM() == [[UIDevice currentDevice] userInterfaceIdiom], "UI_USER_INTERFACE_IDIOM() is the device's idiom");
}

static void testDeprecatedConstants(void) {
    check(NSUnderlinePatternSolid == 0 && NSUnderlinePatternDot == 0x100 && NSUnderlinePatternDash == 0x200
          && NSUnderlinePatternDashDot == 0x300 && NSUnderlinePatternDashDotDot == 0x400 && NSUnderlineByWord == 0x8000,
          "the underline pattern constants");
    check(NSUnderlinePatternDot == NSUnderlineStylePatternDot && NSUnderlineByWord == NSUnderlineStyleByWord, "they are the style values");
    check(UITextWritingDirectionNatural == -1 && UITextWritingDirectionLeftToRight == 0 && UITextWritingDirectionRightToLeft == 1,
          "the writing direction constants");
    check(NSStringDrawingOptionsResolvesNaturalAlignmentWithBaseWritingDirection == 512, "the natural alignment drawing option");
    NSStringDrawingOptions options = NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingOptionsResolvesNaturalAlignmentWithBaseWritingDirection;
    check(options == 513, "it combines with the other options");
}

int main(void) {
    @autoreleasepool {
        testGeometryHeader();
        testDirectionalEquality();
        testPointerAccessoryHeader();
        testInterfaceIdiom();
        testDeprecatedConstants();
    }
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}

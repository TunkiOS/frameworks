// NSAttributedString.h alone declares the underline style and the six older
// names of its patterns: this file imports no other UIKit header, so each
// name below must come through it. Built against the SDK and against this
// repository's UIKit by Scripts/test-uikit-headers.sh.
#import <UIKit/NSAttributedString.h>
#include <stdio.h>

static int failures = 0;

static void check(BOOL condition, const char *message) {
    if (!condition) {
        printf("FAIL: %s\n", message);
        failures++;
    }
}

int main(void) {
    @autoreleasepool {
        NSUnderlineStyle style = NSUnderlineStyleSingle | NSUnderlineStylePatternDash | NSUnderlineStyleByWord;
        check(style == 0x8201, "NSUnderlineStyle from NSAttributedString.h");
        check(NSUnderlineStyleNone == 0 && NSUnderlineStyleThick == 0x02 && NSUnderlineStyleDouble == 0x09,
              "the line styles' values");
        // The older names have their replacements' values.
        check(NSUnderlinePatternSolid == NSUnderlineStylePatternSolid && NSUnderlinePatternSolid == 0, "NSUnderlinePatternSolid");
        check(NSUnderlinePatternDot == NSUnderlineStylePatternDot && NSUnderlinePatternDot == 0x0100, "NSUnderlinePatternDot");
        check(NSUnderlinePatternDash == NSUnderlineStylePatternDash && NSUnderlinePatternDash == 0x0200, "NSUnderlinePatternDash");
        check(NSUnderlinePatternDashDot == NSUnderlineStylePatternDashDot && NSUnderlinePatternDashDot == 0x0300, "NSUnderlinePatternDashDot");
        check(NSUnderlinePatternDashDotDot == NSUnderlineStylePatternDashDotDot && NSUnderlinePatternDashDotDot == 0x0400, "NSUnderlinePatternDashDotDot");
        check(NSUnderlineByWord == NSUnderlineStyleByWord && NSUnderlineByWord == 0x8000, "NSUnderlineByWord");
        printf("%ld %ld %ld %ld %ld %ld\n", (long)NSUnderlinePatternSolid, (long)NSUnderlinePatternDot, (long)NSUnderlinePatternDash,
               (long)NSUnderlinePatternDashDot, (long)NSUnderlinePatternDashDotDot, (long)NSUnderlineByWord);
    }
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}

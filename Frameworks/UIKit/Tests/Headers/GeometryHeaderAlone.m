// UIGeometry.h alone brings in the insets and offsets: this file imports no
// other UIKit header, so each name below must come through it. Built against
// the SDK and against this repository's UIKit by Scripts/test-uikit-headers.sh.
#import <UIKit/UIGeometry.h>
#include <stdio.h>

static int failures = 0;

static void check(BOOL condition, const char *message) {
    if (!condition) {
        printf("FAIL: %s\n", message);
        failures++;
    }
}

int main(void) {
    UIEdgeInsets insets = UIEdgeInsetsMake(1, 2, 3, 4);
    check(insets.top == 1 && insets.left == 2 && insets.bottom == 3 && insets.right == 4, "UIEdgeInsetsMake from UIGeometry.h");
    check(UIEdgeInsetsEqualToEdgeInsets(insets, UIEdgeInsetsMake(1, 2, 3, 4)), "UIEdgeInsetsEqualToEdgeInsets from UIGeometry.h");
    CGRect rect = UIEdgeInsetsInsetRect(CGRectMake(0, 0, 10, 10), insets);
    check(CGRectEqualToRect(rect, CGRectMake(2, 1, 4, 6)), "UIEdgeInsetsInsetRect from UIGeometry.h");
    NSDirectionalEdgeInsets directional = NSDirectionalEdgeInsetsMake(1, 2, 3, 4);
    check(directional.leading == 2 && directional.trailing == 4, "NSDirectionalEdgeInsetsMake from UIGeometry.h");
    UIOffset offset = UIOffsetMake(1, 2);
    check(offset.horizontal == 1 && offset.vertical == 2 && UIOffsetEqualToOffset(offset, UIOffsetMake(1, 2)), "UIOffsetMake from UIGeometry.h");
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}

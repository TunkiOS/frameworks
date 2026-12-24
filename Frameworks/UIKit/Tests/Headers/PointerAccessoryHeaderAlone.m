// UIPointerAccessory.h alone declares the pointer accessory and its position:
// this file imports no other UIKit header, so each name below must come
// through it. Built against the SDK and against this repository's UIKit by
// Scripts/test-uikit-headers.sh.
#import <UIKit/UIPointerAccessory.h>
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
        UIPointerAccessoryPosition position = UIPointerAccessoryPositionMake(5, 0.5);
        check(position.offset == 5 && position.angle == 0.5, "UIPointerAccessoryPositionMake from UIPointerAccessory.h");
        check([UIPointerAccessory class] != Nil, "UIPointerAccessory from UIPointerAccessory.h");
    }
    if (failures == 0) printf("ok\n");
    return failures == 0 ? 0 : 1;
}

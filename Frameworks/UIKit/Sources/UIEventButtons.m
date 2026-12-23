#import <UIKit/UIEvent.h>

// Button numbers count from 1 for the primary button; 0 names it too. The
// mask stops at the last bit a positive NSInteger has room for after the
// shift, so numbers past 62 have none. Recorded from the system's function on
// Mac Catalyst 27.0 for -3 through 66; Tests/EventAdditionsTests.swift pins it.
UIEventButtonMask UIEventButtonMaskForButtonNumber(NSInteger buttonNumber) {
    if (buttonNumber < 0 || buttonNumber > 62) return 0;
    if (buttonNumber == 0) return UIEventButtonMaskPrimary;
    return (UIEventButtonMask)((NSInteger)1 << (buttonNumber - 1));
}

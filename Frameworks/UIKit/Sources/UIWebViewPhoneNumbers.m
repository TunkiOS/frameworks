// The web view's phone number setting. It is written in Objective-C because
// the SDK retired it before Mac Catalyst existed, so Swift there cannot see
// it to implement it.

#import <UIKit/UIKit.h>

@implementation UIWebView (UIWebViewPhoneNumbers)

// QUIRK: the setting is a view of dataDetectorTypes: it reads whether phone
// numbers are among them, and setting it makes phone numbers the only kind,
// or none; observed through key-value coding on Mac Catalyst 27.0, pinned by
// runWebViewTests.
- (BOOL)detectsPhoneNumbers {
    return (self.dataDetectorTypes & UIDataDetectorTypePhoneNumber) != 0;
}

- (void)setDetectsPhoneNumbers:(BOOL)detectsPhoneNumbers {
    self.dataDetectorTypes = detectsPhoneNumbers ? UIDataDetectorTypePhoneNumber : UIDataDetectorTypeNone;
}

@end

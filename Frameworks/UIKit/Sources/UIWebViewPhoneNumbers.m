// The web view's phone number setting. It is written in Objective-C because
// the SDK retired it before Mac Catalyst existed, so Swift there cannot see
// it to implement it.

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static char phoneNumbersKey;

@implementation UIWebView (UIWebViewPhoneNumbers)

// On until set.
- (BOOL)detectsPhoneNumbers {
    NSNumber *kept = objc_getAssociatedObject(self, &phoneNumbersKey);
    return kept ? kept.boolValue : YES;
}

- (void)setDetectsPhoneNumbers:(BOOL)detectsPhoneNumbers {
    objc_setAssociatedObject(self, &phoneNumbersKey, @(detectsPhoneNumbers), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

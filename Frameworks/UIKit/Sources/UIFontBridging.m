#import <TargetConditionals.h>
#import <UIKit/UIKit.h>
#import <CoreText/CoreText.h>

NS_ASSUME_NONNULL_BEGIN

// Fonts and descriptors are toll-free bridged with Core Text's, so CFGetTypeID gives Core Text's types for them. It asks
// an Objective-C object's _cfTypeID, as Core Text's tests observe.

@interface NSObject (UIKitTypeIdentifier)
- (CFTypeID)_cfTypeID;
@end

/// Whether the Core Text that is loaded hands out this framework's objects. One that doesn't isn't to take them for its own.
static BOOL bridgesFonts(void) {
    static BOOL bridges;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        id descriptor = CFBridgingRelease(CTFontDescriptorCreateWithAttributes((__bridge CFDictionaryRef)@{}));
        bridges = [descriptor respondsToSelector:NSSelectorFromString(@"_coreTextFontDescriptor")];
    });
    return bridges;
}

@implementation UIFont (UIKitTypeIdentifier)
- (CFTypeID)_cfTypeID { return bridgesFonts() ? CTFontGetTypeID() : [super _cfTypeID]; }
@end

@implementation UIFontDescriptor (UIKitTypeIdentifier)
- (CFTypeID)_cfTypeID { return bridgesFonts() ? CTFontDescriptorGetTypeID() : [super _cfTypeID]; }
@end

NS_ASSUME_NONNULL_END

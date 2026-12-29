//
//  CoreAnimation_Private.m
//  SwiftUI_SPI

#import "CoreAnimation_Private.h"

#if __has_include(<QuartzCore/CoreAnimation.h>)

#import "../SwiftUIShims.h"
#import "CAPresentationModifier.h"
#import <objc/runtime.h>

#if __has_include(<QuartzCore/CAPresentationModifier.h>)
@implementation CAPresentationModifierGroup (SwiftUI_SPI)
+ (instancetype)swiftUI_groupWithCapacity:(NSUInteger)capacity {
    return [self groupWithCapacity:capacity];
}
@end
#endif

@implementation NSValue (SwiftUI_SPI)
+ (NSValue *)valueWithCAColorMatrix_openswiftui_safe_wrapper:(CAColorMatrix)t {
    SWIFTUI_SAFE_WRAPPER_IMP(NSValue *, @"valueWithCAColorMatrix:", nil, CAColorMatrix);
    return func(self, selector, t);
}
@end

@implementation CADisplayLink (SwiftUI_SPI)

+ (instancetype)displayLinkWithDisplay_openswiftui_safe_wrapper:(CADisplay *)display target:(id)target selector:(SEL)targetSelector {
    SWIFTUI_SAFE_WRAPPER_IMP(CADisplayLink *, @"displayLinkWithDisplay:target:selector:", nil, CADisplay *, id, SEL);
    return func(self, selector, display, target, targetSelector);
}

- (CADisplay *)display_openswiftui_safe_wrapper {
    SWIFTUI_SAFE_WRAPPER_IMP(CADisplay *, @"display", nil);
    return func(self, selector);
}

- (void)setHighFrameRateReasons_openswiftui_safe_wrapper:(const uint32_t *)reasons count:(NSInteger)count {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"setHighFrameRateReasons:count:", , const uint32_t *, NSInteger);
    return func(self, selector, reasons, count);
}
@end

#endif /* CoreAnimation.h */

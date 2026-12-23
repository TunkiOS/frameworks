//
//  SwiftUIUIKitSubviews.m
//  SwiftUI_SPI
//
//  Status: Complete
//  Audited for 6.5.4

#include "SwiftUIUIKitSubviews.h"

#if SWIFTUI_TARGET_OS_DARWIN

#include "SwiftUICoreViewFunctions.h"
#include <QuartzCore/QuartzCore.h>
#if SWIFTUI_TARGET_OS_IOS || SWIFTUI_TARGET_OS_VISION
#include <UIKit/UIKit.h>
#else
#include <AppKit/AppKit.h>
#endif

// MARK: - UIKit Private API

SWIFTUI_EXPORT CALayer * _Nullable CALayerGetSuperlayer(CALayer *layer);

@interface NSObject ()
- (void)_invalidateSubviewCache;
- (NSInteger)_compatSublayerCount;
- (CALayer *)_compatSublayerAtIndex:(NSInteger)index;
@end

// MARK: - UIKit Add Subview

void _SwiftUIUIKitAddSubview(id child, id parent, NSInteger index) {
    CALayer *parentLayer = [parent layer];
    // This implementation's layers answer for a sublayer without making the whole array,
    // which would be made again after each move.
    BOOL direct = [parentLayer respondsToSelector:@selector(_compatSublayerAtIndex:)];
    NSArray<CALayer *> *sublayers = direct ? nil : [parentLayer sublayers];
    NSUInteger count = direct ? (NSUInteger)[(id)parentLayer _compatSublayerCount] : (sublayers ? [sublayers count] : 0);
    #define SUBLAYER(i) (direct ? [(id)parentLayer _compatSublayerAtIndex:(NSInteger)(i)] : sublayers[(i)])
    CALayer *childLayer = [child layer];
    if (count > index && SUBLAYER(index) == childLayer) {
        return;
    }
    if (CALayerGetSuperlayer(childLayer) != parentLayer) {
        [parent swiftui_insertRenderedSubview:child atIndex:(NSInteger)index];
    } else {
        NSUInteger nextIndex = index + 1;
        if (nextIndex < count && SUBLAYER(nextIndex) == childLayer) {
            childLayer = SUBLAYER(index);
            assert(childLayer);
            index = count;
        }
        [parentLayer insertSublayer:childLayer atIndex:(unsigned)index];
        [parent _invalidateSubviewCache];
    }
    #undef SUBLAYER
}

#endif /* SWIFTUI_TARGET_OS_DARWIN */

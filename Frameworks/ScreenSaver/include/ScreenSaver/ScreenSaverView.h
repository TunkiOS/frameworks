#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <stdlib.h>
#import <limits.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos)
@interface ScreenSaverView : NSView {
@private
    NSTimer *_animationTimer;
    NSTimeInterval _timeInterval;
    BOOL _isPreview;
    void *_reserved1;
    void *_reserved2;
    void *_reserved3;
}
+ (NSBackingStoreType)backingStoreType API_UNAVAILABLE(ios, tvos, watchos);
+ (BOOL)performGammaFade API_UNAVAILABLE(ios, tvos, watchos);
- (nullable instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)isPreview __attribute__((objc_designated_initializer)) API_UNAVAILABLE(ios, tvos, watchos);
@property (atomic) NSTimeInterval animationTimeInterval;
- (void)startAnimation API_UNAVAILABLE(ios, tvos, watchos);
- (void)stopAnimation API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, getter=isAnimating, atomic) BOOL animating;
- (void)drawRect:(NSRect)rect API_UNAVAILABLE(ios, tvos, watchos);
- (void)animateOneFrame API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) BOOL hasConfigureSheet;
@property (readonly, strong) NSWindow * _Nullable configureSheet;
@property (readonly, getter=isPreview, atomic) BOOL preview;
@end

#ifdef __cplusplus
}
#endif

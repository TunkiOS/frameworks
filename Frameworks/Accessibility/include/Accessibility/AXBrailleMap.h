#pragma once
#include <os/availability.h>
#include <Accessibility/AXFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.2), tvos(15.2), watchos(8.2), macos(12.1))
@interface AXBrailleMap : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) CGSize dimensions;
- (void)setHeight:(float)status atPoint:(CGPoint)point;
- (float)heightAtPoint:(CGPoint)point;
- (void)presentImage:(nonnull CGImageRef)image;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (id);
int (id);
#endif
#ifdef __OBJC__

@protocol AXBrailleMapRenderer <NSObject>
@optional
@property (assign, nonatomic) CGRect accessibilityBrailleMapRenderRegion API_AVAILABLE(ios(15.2), macos(12.1), tvos(15.2), watchos(8.2));
@property (copy, nonatomic) void (^ _Nonnull accessibilityBrailleMapRenderer)(AXBrailleMap * _Nonnull) API_AVAILABLE(ios(15.2), macos(12.1), tvos(15.2), watchos(8.2));
@end

#endif

#ifdef __cplusplus
}
#endif

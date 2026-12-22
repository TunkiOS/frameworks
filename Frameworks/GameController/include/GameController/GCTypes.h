#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

struct API_AVAILABLE(macos(14.3), ios(17.4), tvos(17.4), visionos(1.1)) __attribute__((objc_boxable)) GCPoint2 {
    float x;
    float y;
};
struct GCPoint2;
typedef struct GCPoint2 GCPoint2;
__attribute__((visibility("default"))) extern const GCPoint2 GCPoint2Zero API_AVAILABLE(macos(14.3), ios(17.4), tvos(17.4), visionos(1.1));
/// A point with the two coordinates.
NS_INLINE GCPoint2 GCPoint2Make(float x, float y) {
    GCPoint2 point = {x, y};
    return point;
}
/// Whether two points have the same coordinates.
NS_INLINE BOOL GCPoint2Equal(GCPoint2 point1, GCPoint2 point2) { return point1.x == point2.x && point1.y == point2.y; }
__attribute__((visibility("default"))) extern NSString * _Nonnull NSStringFromGCPoint2(GCPoint2 point) API_AVAILABLE(macos(14.3), ios(17.4), tvos(17.4), visionos(1.1));

@interface NSValue(GCTypes)
+ (nonnull instancetype)valueWithGCPoint2:(GCPoint2)point API_AVAILABLE(macos(14.3), ios(17.4), tvos(17.4), visionos(1.1));
@property (readonly, nonatomic) GCPoint2 GCPoint2Value API_AVAILABLE(ios(17.4), macos(14.3), tvos(17.4), visionos(1.1));
@end

#ifdef __cplusplus
}
#endif

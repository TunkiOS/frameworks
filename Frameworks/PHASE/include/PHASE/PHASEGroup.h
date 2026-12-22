#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEGroup : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier __attribute__((objc_designated_initializer));
- (void)registerWithEngine:(nonnull PHASEEngine *)engine __attribute__((swift_name("register(engine:)")));
- (void)unregisterFromEngine;
- (void)fadeGain:(double)gain duration:(double)duration curveType:(PHASECurveType)curveType __attribute__((swift_name("fadeGain(gain:duration:curveType:)")));
- (void)fadeRate:(double)rate duration:(double)duration curveType:(PHASECurveType)curveType __attribute__((swift_name("fadeRate(rate:duration:curveType:)")));
- (void)mute;
- (void)unmute;
- (void)solo;
- (void)unsolo;
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (assign, nonatomic) double gain;
@property (assign, nonatomic) double rate;
@property (readonly, getter=isMuted) BOOL muted;
@property (readonly, getter=isSoloed) BOOL soloed;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>
#import <PHASE/PHASEEnvelope.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEDistanceModelFadeOutParameters : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithCullDistance:(double)cullDistance __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) double cullDistance;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEDistanceModelParameters : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (nonatomic, strong, nullable) PHASEDistanceModelFadeOutParameters *fadeOutParameters;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEGeometricSpreadingDistanceModelParameters : PHASEDistanceModelParameters
- (nonnull instancetype)init;
@property (nonatomic) double rolloffFactor;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEEnvelopeDistanceModelParameters : PHASEDistanceModelParameters
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEnvelope:(nonnull PHASEEnvelope *)envelope __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, strong) PHASEEnvelope * _Nonnull envelope;
@end

#ifdef __cplusplus
}
#endif

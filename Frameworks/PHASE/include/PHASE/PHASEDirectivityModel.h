#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASECardioidDirectivityModelSubbandParameters : NSObject
- (nonnull instancetype)init;
@property (nonatomic) double frequency;
@property (nonatomic) double pattern;
@property (nonatomic) double sharpness;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEConeDirectivityModelSubbandParameters : NSObject
- (nonnull instancetype)init;
- (void)setInnerAngle:(double)innerAngle outerAngle:(double)outerAngle __attribute__((swift_name("setAngles(innerAngle:outerAngle:)")));
@property (nonatomic) double frequency;
@property (readonly) double innerAngle;
@property (readonly) double outerAngle;
@property (nonatomic) double outerGain;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEDirectivityModelParameters : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASECardioidDirectivityModelParameters : PHASEDirectivityModelParameters
- (nonnull instancetype)initWithSubbandParameters:(nonnull NSArray<PHASECardioidDirectivityModelSubbandParameters *> *)subbandParameters;
@property (readonly, nonatomic, strong) NSArray<PHASECardioidDirectivityModelSubbandParameters *> * _Nonnull subbandParameters;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEConeDirectivityModelParameters : PHASEDirectivityModelParameters
- (nonnull instancetype)initWithSubbandParameters:(nonnull NSArray<PHASEConeDirectivityModelSubbandParameters *> *)subbandParameters;
@property (readonly, nonatomic, strong) NSArray<PHASEConeDirectivityModelSubbandParameters *> * _Nonnull subbandParameters;
@end

#ifdef __cplusplus
}
#endif

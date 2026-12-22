#pragma once
#include <os/availability.h>
#import <PHASE/PHASEGroup.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEGroupPresetSetting : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithGain:(double)gain rate:(double)rate gainCurveType:(PHASECurveType)gainCurveType rateCurveType:(PHASECurveType)rateCurveType __attribute__((swift_name("init(gain:rate:gainCurveType:rateCurveType:)")));
@property (readonly, nonatomic) double gain;
@property (readonly, nonatomic) double rate;
@property (readonly, nonatomic) PHASECurveType gainCurveType;
@property (readonly, nonatomic) PHASECurveType rateCurveType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEGroupPreset : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine settings:(nonnull NSDictionary<NSString *,PHASEGroupPresetSetting *> *)settings timeToTarget:(double)timeToTarget timeToReset:(double)timeToReset __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSDictionary<NSString *,PHASEGroupPresetSetting *> * _Nonnull settings;
@property (readonly, nonatomic) double timeToTarget;
@property (readonly, nonatomic) double timeToReset;
- (void)activate;
- (void)activateWithTimeToTargetOverride:(double)timeToTargetOverride __attribute__((swift_name("activate(timeToTargetOverride:)")));
- (void)deactivate;
- (void)deactivateWithTimeToResetOverride:(double)timeToResetOverride __attribute__((swift_name("deactivate(timeToResetOverride:)")));
@end

#ifdef __cplusplus
}
#endif

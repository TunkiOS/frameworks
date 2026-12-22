#pragma once
#include <os/availability.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSObject.h>
#import <Foundation/NSObjCRuntime.h>

typedef NSString *CHHapticEventParameterID __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDHapticIntensity API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDHapticSharpness API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDAttackTime API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDDecayTime API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDReleaseTime API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDSustained API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDAudioVolume API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDAudioPitch API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDAudioPan API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticEventParameterID CHHapticEventParameterIDAudioBrightness API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
typedef NSString *CHHapticDynamicParameterID __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticIntensityControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticSharpnessControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticAttackTimeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticDecayTimeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDHapticReleaseTimeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioVolumeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioPanControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioBrightnessControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioPitchControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioAttackTimeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioDecayTimeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticDynamicParameterID CHHapticDynamicParameterIDAudioReleaseTimeControl API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos)
@interface CHHapticEventParameter : NSObject
@property (readonly) CHHapticEventParameterID _Nonnull parameterID;
@property (readwrite) float value;
- (nullable instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithParameterID:(nonnull CHHapticEventParameterID)parameterID value:(float)value __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos)
@interface CHHapticDynamicParameter : NSObject
@property (readonly) CHHapticDynamicParameterID _Nonnull parameterID;
@property (readwrite) float value;
@property (readwrite) NSTimeInterval relativeTime;
- (nullable instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithParameterID:(nonnull CHHapticDynamicParameterID)parameterID value:(float)value relativeTime:(NSTimeInterval)time __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos)
@interface CHHapticParameterCurveControlPoint : NSObject
@property (readwrite) NSTimeInterval relativeTime;
@property (readwrite) float value;
- (nullable instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRelativeTime:(NSTimeInterval)time value:(float)value __attribute__((objc_designated_initializer));
@end

@interface CHHapticParameterCurve : NSObject
@property (readonly) CHHapticDynamicParameterID _Nonnull parameterID;
@property (readwrite) NSTimeInterval relativeTime;
@property (readonly) NSArray<CHHapticParameterCurveControlPoint *> * _Nonnull controlPoints;
- (nullable instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithParameterID:(nonnull CHHapticDynamicParameterID)parameterID controlPoints:(nonnull NSArray<CHHapticParameterCurveControlPoint *> *)controlPoints relativeTime:(NSTimeInterval)relativeTime __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

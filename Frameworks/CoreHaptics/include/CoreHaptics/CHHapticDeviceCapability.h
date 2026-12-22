#pragma once
#include <os/availability.h>
#import <CoreHaptics/CHHapticParameter.h>
#import <CoreHaptics/CHHapticEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(14.0)) API_UNAVAILABLE(watchos)
@protocol CHHapticParameterAttributes <NSObject>
@property (readonly) float minValue;
@property (readonly) float maxValue;
@property (readonly) float defaultValue;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(14.0)) API_UNAVAILABLE(watchos)
@protocol CHHapticDeviceCapability
@property (readonly) BOOL supportsHaptics;
@property (readonly) BOOL supportsAudio;
- (nullable id<CHHapticParameterAttributes>)attributesForEventParameter:(nonnull CHHapticEventParameterID)inParameter eventType:(nonnull CHHapticEventType)type error:(NSError * _Nullable * _Nullable)outError;
- (nullable id<CHHapticParameterAttributes>)attributesForDynamicParameter:(nonnull CHHapticDynamicParameterID)inParameter error:(NSError * _Nullable * _Nullable)outError;
@end

#ifdef __cplusplus
}
#endif

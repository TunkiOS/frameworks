#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// How much a machine is under strain.
typedef NSString *AVCaptureSystemPressureLevel __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// The level of this name: nominal.
extern const AVCaptureSystemPressureLevel _Nonnull AVCaptureSystemPressureLevelNominal API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// The level of this name: fair.
extern const AVCaptureSystemPressureLevel _Nonnull AVCaptureSystemPressureLevelFair API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// The level of this name: serious.
extern const AVCaptureSystemPressureLevel _Nonnull AVCaptureSystemPressureLevelSerious API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// The level of this name: critical.
extern const AVCaptureSystemPressureLevel _Nonnull AVCaptureSystemPressureLevelCritical API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// The level of this name: shutdown.
extern const AVCaptureSystemPressureLevel _Nonnull AVCaptureSystemPressureLevelShutdown API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVCaptureSystemPressureFactors : NSUInteger;
typedef enum AVCaptureSystemPressureFactors AVCaptureSystemPressureFactors;

enum API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos) AVCaptureSystemPressureFactors : NSUInteger {
    AVCaptureSystemPressureFactorNone = 0UL,
    AVCaptureSystemPressureFactorSystemTemperature = (1UL << 0),
    AVCaptureSystemPressureFactorPeakPower = (1UL << 1),
    AVCaptureSystemPressureFactorDepthModuleTemperature = (1UL << 2),
    AVCaptureSystemPressureFactorCameraTemperature API_AVAILABLE(ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos) = (1UL << 3),
    AVCaptureSystemPressureFactorBatteryStress API_AVAILABLE(ios(27.0), macCatalyst(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos, watchos) = (1UL << 4)
};
@class AVCaptureSystemPressureStateInternal;

API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos)
@interface AVCaptureSystemPressureState : NSObject {
@private
    AVCaptureSystemPressureStateInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, atomic) AVCaptureSystemPressureLevel _Nonnull level;
@property (readonly, atomic) AVCaptureSystemPressureFactors factors;
@end

#ifdef __cplusplus
}
#endif

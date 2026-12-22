#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

typedef NSString *AVCaptureSystemPressureLevel __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

extern const AVCaptureSystemPressureLevel AVCaptureSystemPressureLevelNominal API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
extern const AVCaptureSystemPressureLevel AVCaptureSystemPressureLevelFair API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
extern const AVCaptureSystemPressureLevel AVCaptureSystemPressureLevelSerious API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
extern const AVCaptureSystemPressureLevel AVCaptureSystemPressureLevelCritical API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
extern const AVCaptureSystemPressureLevel AVCaptureSystemPressureLevelShutdown API_AVAILABLE(ios(11.1), macCatalyst(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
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
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, atomic) AVCaptureSystemPressureLevel _Nonnull level;
@property (readonly, atomic) AVCaptureSystemPressureFactors factors;
@end

#ifdef __cplusplus
}
#endif

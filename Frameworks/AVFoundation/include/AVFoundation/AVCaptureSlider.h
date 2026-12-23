#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureControl.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureSlider : AVCaptureControl
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName minValue:(float)minValue maxValue:(float)maxValue __attribute__((swift_private));
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName minValue:(float)minValue maxValue:(float)maxValue step:(float)step __attribute__((swift_private));
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName values:(nonnull NSArray<NSNumber *> *)values __attribute__((swift_private));
@property (assign, nonatomic) float value;
@property (copy, nonatomic, nullable) NSString *localizedValueFormat;
@property (copy, nonatomic, nonnull) NSArray<NSNumber *> *prominentValues __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSString * _Nonnull localizedTitle;
@property (readonly, copy, nonatomic) NSString * _Nonnull symbolName;
@property (copy, nonatomic, nullable) NSString *accessibilityIdentifier;
- (void)setActionQueue:(nonnull dispatch_queue_t)actionQueue action:(nonnull void (^)(float))action __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif

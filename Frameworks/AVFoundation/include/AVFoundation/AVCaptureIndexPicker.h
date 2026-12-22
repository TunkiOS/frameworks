#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureControl.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureIndexPicker : AVCaptureControl
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName numberOfIndexes:(NSInteger)numberOfIndexes __attribute__((swift_name("init(_:symbolName:numberOfIndexes:)")));
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName numberOfIndexes:(NSInteger)numberOfIndexes localizedTitleTransform:(nonnull NSString * _Nonnull (^)(NSInteger))localizedTitleTransform __attribute__((swift_name("init(_:symbolName:numberOfIndexes:localizedTitleTransform:)")));
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName localizedIndexTitles:(nonnull NSArray<NSString *> *)localizedIndexTitles __attribute__((swift_name("init(_:symbolName:localizedIndexTitles:)")));
@property (assign, nonatomic) NSInteger selectedIndex;
@property (readonly, copy, nonatomic) NSString * _Nonnull localizedTitle;
@property (readonly, copy, nonatomic) NSString * _Nonnull symbolName;
@property (readonly, assign, nonatomic) NSInteger numberOfIndexes;
@property (readonly, copy, nonatomic) NSArray<NSString *> * _Nonnull localizedIndexTitles;
@property (copy, nonatomic, nullable) NSString *accessibilityIdentifier;
- (void)setActionQueue:(nonnull dispatch_queue_t)actionQueue action:(nonnull void (^)(NSInteger))action __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif

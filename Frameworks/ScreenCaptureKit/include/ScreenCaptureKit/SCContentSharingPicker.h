#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCContentSharingPickerMode : NSUInteger;
typedef enum SCContentSharingPickerMode SCContentSharingPickerMode;

enum API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos) SCContentSharingPickerMode : NSUInteger {
    SCContentSharingPickerModeSingleWindow = 1 << 0,
    SCContentSharingPickerModeMultipleWindows = 1 << 1,
    SCContentSharingPickerModeSingleApplication = 1 << 2,
    SCContentSharingPickerModeMultipleApplications = 1 << 3,
    SCContentSharingPickerModeSingleDisplay = 1 << 4
};
@protocol SCContentSharingPickerObserver;

API_AVAILABLE(macos(14.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0)) __attribute__((swift_private))
@interface SCContentSharingPickerConfiguration<NSCopying> : NSObject
@property (assign, nonatomic) SCContentSharingPickerMode allowedPickerModes API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (nonatomic, strong) NSArray<NSNumber *> * _Nonnull excludedWindowIDs API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (nonatomic, strong) NSArray<NSString *> * _Nonnull excludedBundleIDs API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL allowsChangingSelectedContent API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (assign, nonatomic) BOOL showsMicrophoneControl API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos);
@property (assign, nonatomic) BOOL showsCameraControl API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, visionos);
@end

API_AVAILABLE(macos(14.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0))
@interface SCContentSharingPicker : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, class) SCContentSharingPicker * _Nonnull sharedPicker;
@property (copy, nonatomic) SCContentSharingPickerConfiguration *defaultConfiguration __attribute__((swift_private));
@property (nonatomic, strong, nullable) NSNumber *maximumStreamCount __attribute__((swift_private)) API_AVAILABLE(macCatalyst(18.2), macos(14.0)) API_UNAVAILABLE(ios, tvos, visionos);
@property (getter=isActive, assign, nonatomic) BOOL active;
@property (readonly, getter=isAvailable, nonatomic) BOOL available API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0));
- (void)addObserver:(nonnull id<SCContentSharingPickerObserver>)observer;
- (void)removeObserver:(nonnull id<SCContentSharingPickerObserver>)observer;
- (void)setConfiguration:(nullable SCContentSharingPickerConfiguration *)pickerConfig forStream:(nonnull SCStream *)stream __attribute__((swift_private));
- (void)present API_AVAILABLE(macos(14.0), macCatalyst(18.2), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos);
- (void)presentPickerUsingContentStyle:(SCShareableContentStyle)contentStyle API_AVAILABLE(macos(14.0), macCatalyst(18.2), ios(27.0), visionos(27.0), tvos(27.0));
- (void)presentPickerForStream:(nonnull SCStream *)stream API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (void)presentPickerForStream:(nonnull SCStream *)stream usingContentStyle:(SCShareableContentStyle)contentStyle API_AVAILABLE(macos(14.0), macCatalyst(18.2)) API_UNAVAILABLE(ios, visionos, tvos);
- (void)presentPickerForCurrentApplication API_AVAILABLE(ios(27.0), visionos(27.0), tvos(27.0)) API_UNAVAILABLE(macos, macCatalyst);
@end

API_AVAILABLE(ios(27.0), macCatalyst(18.2), macos(14.0), tvos(27.0), visionos(27.0))
@protocol SCContentSharingPickerObserver <NSObject>
- (void)contentSharingPicker:(nonnull SCContentSharingPicker *)picker didCancelForStream:(nullable SCStream *)stream;
- (void)contentSharingPicker:(nonnull SCContentSharingPicker *)picker didUpdateWithFilter:(nonnull SCContentFilter *)filter forStream:(nullable SCStream *)stream;
- (void)contentSharingPickerStartDidFailWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif

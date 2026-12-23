#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVCaption.h>
#import <AVFoundation/AVCaptionSettings.h>
#import <Foundation/Foundation.h>

@class AVCaptionConversionWarning;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVCaptionConversionValidatorStatus : NSInteger;
typedef enum AVCaptionConversionValidatorStatus AVCaptionConversionValidatorStatus;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos) AVCaptionConversionValidatorStatus : NSInteger {
    AVCaptionConversionValidatorStatusUnknown = 0,
    AVCaptionConversionValidatorStatusValidating = 1,
    AVCaptionConversionValidatorStatusCompleted = 2,
    AVCaptionConversionValidatorStatusStopped = 3
};

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface AVCaptionConversionValidator : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)captionConversionValidatorWithCaptions:(nonnull NSArray<AVCaption *> *)captions timeRange:(CMTimeRange)timeRange conversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings;
- (nonnull instancetype)initWithCaptions:(nonnull NSArray<AVCaption *> *)captions timeRange:(CMTimeRange)timeRange conversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings;
/// How far it is.
@property (readonly) AVCaptionConversionValidatorStatus status;
@property (readonly) NSArray<AVCaption *> * _Nonnull captions;
/// The part of the time that it is about.
@property (readonly) CMTimeRange timeRange;
- (void)validateCaptionConversionWithWarningHandler:(nonnull void (^)(AVCaptionConversionWarning * _Nullable))handler;
- (void)stopValidating;
@property (readonly) NSArray<AVCaptionConversionWarning *> * _Nonnull warnings;
@end

@class AVCaptionConversionAdjustment;
/// What is wrong with captions for a format.
typedef NSString *AVCaptionConversionWarningType __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// There is more in some time than the format allows.
extern const AVCaptionConversionWarningType _Nonnull AVCaptionConversionWarningTypeExcessMediaData API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface AVCaptionConversionWarning : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) AVCaptionConversionWarningType _Nonnull warningType;
@property (readonly) NSRange rangeOfCaptions;
@property (readonly, nullable) AVCaptionConversionAdjustment *adjustment;
@end

/// What would put it right.
typedef NSString *AVCaptionConversionAdjustmentType __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// Other times.
extern const AVCaptionConversionAdjustmentType _Nonnull AVCaptionConversionAdjustmentTypeTimeRange API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface AVCaptionConversionAdjustment : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) AVCaptionConversionAdjustmentType _Nonnull adjustmentType;
@end

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface AVCaptionConversionTimeRangeAdjustment : AVCaptionConversionAdjustment
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) CMTime startTimeOffset;
@property (readonly) CMTime durationOffset;
@end

#ifdef __cplusplus
}
#endif

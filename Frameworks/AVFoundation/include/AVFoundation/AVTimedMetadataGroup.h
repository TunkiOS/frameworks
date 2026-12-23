#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVTimedMetadataGroupInternal;
@class AVDateRangeMetadataGroupInternal;
@class AVMetadataItem;

#ifdef __cplusplus
extern "C" {
#endif

/// Metadata that belongs together.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMetadataGroup : NSObject
/// The metadata it has.
@property (readonly, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

/// Telling groups apart.
@interface AVMetadataGroup(AVMetadataGroupIdentification)
/// What kind of group it is, or nil.
@property (readonly, nonatomic, nullable) NSString *classifyingLabel API_AVAILABLE(ios(9.3), macos(10.11.3), tvos(9.2), watchos(2.3), visionos(1.0));
/// What no other group has, or nil.
@property (readonly, nonatomic, nullable) NSString *uniqueID API_AVAILABLE(ios(9.3), macos(10.11.3), tvos(9.2), watchos(2.3), visionos(1.0));
@end

/// Metadata that holds for some time.
API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVTimedMetadataGroup : AVMetadataGroup <NSCopying, NSMutableCopying> {
@private
    AVTimedMetadataGroupInternal *_priv;
}
/// Makes one from items and a time.
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVMetadataItem *> *)items timeRange:(CMTimeRange)timeRange;
/// Makes one from a sample of a track with metadata, or nil.
- (nullable instancetype)initWithSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// When it holds.
@property (readonly, nonatomic) CMTimeRange timeRange;
/// The metadata it has.
@property (readonly, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

/// Writing it.
@interface AVTimedMetadataGroup(AVTimedMetadataGroupSerializationSupport)
/// The format that a track for it needs. The caller releases it.
- (nullable CMMetadataFormatDescriptionRef)copyFormatDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0)) __attribute__((cf_returns_retained));
@end

/// One that can be changed.
API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableTimedMetadataGroup : AVTimedMetadataGroup {
@private
    AVTimedMetadataGroupInternal *_mutablePriv;
}
/// When it holds.
@property (readwrite, nonatomic) CMTimeRange timeRange;
/// The metadata it has.
@property (readwrite, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

/// Metadata that holds from a date to a date.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVDateRangeMetadataGroup : AVMetadataGroup <NSCopying, NSMutableCopying> {
@private
    AVDateRangeMetadataGroupInternal *_priv;
}
/// Makes one from items and two dates. The second may be nil.
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVMetadataItem *> *)items startDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate;
/// When it begins to hold.
@property (readonly, copy, nonatomic) NSDate * _Nonnull startDate;
/// When it ends, or nil if that isn't known.
@property (readonly, copy, nonatomic, nullable) NSDate *endDate;
/// The metadata it has.
@property (readonly, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

/// One that can be changed.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMutableDateRangeMetadataGroup : AVDateRangeMetadataGroup {
@private
    AVDateRangeMetadataGroupInternal *_mutablePriv;
}
/// When it begins to hold.
@property (readwrite, copy, nonatomic) NSDate * _Nonnull startDate;
/// When it ends, or nil if that isn't known.
@property (readwrite, copy, nonatomic, nullable) NSDate *endDate;
/// The metadata it has.
@property (readwrite, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

#ifdef __cplusplus
}
#endif

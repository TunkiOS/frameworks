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

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMetadataGroup : NSObject
@property (readonly, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

@interface AVMetadataGroup(AVMetadataGroupIdentification)
@property (readonly, nonatomic, nullable) NSString *classifyingLabel API_AVAILABLE(ios(9.3), macos(10.11.3), tvos(9.2), watchos(2.3), visionos(1.0));
@property (readonly, nonatomic, nullable) NSString *uniqueID API_AVAILABLE(ios(9.3), macos(10.11.3), tvos(9.2), watchos(2.3), visionos(1.0));
@end

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVTimedMetadataGroup : AVMetadataGroup <NSCopying, NSMutableCopying> {
@private
    AVTimedMetadataGroupInternal *_priv;
}
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVMetadataItem *> *)items timeRange:(CMTimeRange)timeRange;
- (nullable instancetype)initWithSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) CMTimeRange timeRange;
@property (readonly, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

@interface AVTimedMetadataGroup(AVTimedMetadataGroupSerializationSupport)
- (nullable CMMetadataFormatDescriptionRef)copyFormatDescription API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0)) __attribute__((cf_returns_retained));
@end

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableTimedMetadataGroup : AVTimedMetadataGroup {
@private
    AVTimedMetadataGroupInternal *_mutablePriv;
}
@property (readwrite, nonatomic) CMTimeRange timeRange;
@property (readwrite, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVDateRangeMetadataGroup : AVMetadataGroup <NSCopying, NSMutableCopying> {
@private
    AVDateRangeMetadataGroupInternal *_priv;
}
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVMetadataItem *> *)items startDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate;
@property (readonly, copy, nonatomic) NSDate * _Nonnull startDate;
@property (readonly, copy, nonatomic, nullable) NSDate *endDate;
@property (readonly, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0))
@interface AVMutableDateRangeMetadataGroup : AVDateRangeMetadataGroup {
@private
    AVDateRangeMetadataGroupInternal *_mutablePriv;
}
@property (readwrite, copy, nonatomic) NSDate * _Nonnull startDate;
@property (readwrite, copy, nonatomic, nullable) NSDate *endDate;
@property (readwrite, copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull items;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>

@class AVCaptionGroupInternal;
@class AVCaption;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaptionGroup : NSObject {
@private
    AVCaptionGroupInternal *_internal;
}
- (nonnull instancetype)initWithCaptions:(nonnull NSArray<AVCaption *> *)captions timeRange:(CMTimeRange)timeRange;
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange;
/// The part of the time that it is about.
@property (readonly, nonatomic) CMTimeRange timeRange;
@property (readonly, nonatomic) NSArray<AVCaption *> * _Nonnull captions;
@end

#ifdef __cplusplus
}
#endif

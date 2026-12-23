#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVSampleCursor.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMSync.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVSampleBufferRequest;
@class AVSampleBufferGeneratorBatch;
@class AVSampleBufferGeneratorInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleBufferGenerator : NSObject {
@private
    AVSampleBufferGeneratorInternal *_generator;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset timebase:(nullable CMTimebaseRef)timebase __attribute__((objc_designated_initializer));
- (nullable CMSampleBufferRef)createSampleBufferForRequest:(nonnull AVSampleBufferRequest *)request error:(NSError * _Nullable * _Nullable)outError __attribute__((cf_returns_retained)) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) __attribute__((swift_name("makeSampleBuffer(for:)")));
- (nullable CMSampleBufferRef)createSampleBufferForRequest:(nonnull AVSampleBufferRequest *)request __attribute__((cf_returns_retained)) API_DEPRECATED("No longer supported.", macos(10.10, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (nonnull AVSampleBufferGeneratorBatch *)makeBatch API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
- (nullable CMSampleBufferRef)createSampleBufferForRequest:(nonnull AVSampleBufferRequest *)request addingToBatch:(nonnull AVSampleBufferGeneratorBatch *)batch error:(NSError * _Nullable * _Nullable)outError __attribute__((cf_returns_retained)) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0)) __attribute__((swift_name("makeSampleBuffer(for:addTo:)")));
+ (void)notifyOfDataReadyForSampleBuffer:(nonnull CMSampleBufferRef)sbuf completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_async_error(zero_argument, 1)));
@end

enum __attribute__((enum_extensibility(open))) AVSampleBufferRequestDirection : NSInteger;
typedef enum AVSampleBufferRequestDirection AVSampleBufferRequestDirection;

enum AVSampleBufferRequestDirection : NSInteger {
    AVSampleBufferRequestDirectionForward = +1,
    AVSampleBufferRequestDirectionNone = 0,
    AVSampleBufferRequestDirectionReverse = -1
};
enum __attribute__((enum_extensibility(open))) AVSampleBufferRequestMode : NSInteger;
typedef enum AVSampleBufferRequestMode AVSampleBufferRequestMode;

enum AVSampleBufferRequestMode : NSInteger {
    AVSampleBufferRequestModeImmediate = 0,
    AVSampleBufferRequestModeScheduled = 1,
    AVSampleBufferRequestModeOpportunistic = 2
};
@class AVSampleBufferRequestInternal;

API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleBufferRequest : NSObject {
@private
    AVSampleBufferRequestInternal *_request;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithStartCursor:(nonnull AVSampleCursor *)startCursor __attribute__((objc_designated_initializer));
@property (readonly, retain, nonatomic) AVSampleCursor * _Nonnull startCursor;
@property (assign, nonatomic) AVSampleBufferRequestDirection direction;
@property (retain, nonatomic, nullable) AVSampleCursor *limitCursor;
@property (assign, nonatomic) NSInteger preferredMinSampleCount;
@property (assign, nonatomic) NSInteger maxSampleCount;
@property (assign, nonatomic) AVSampleBufferRequestMode mode;
@property (assign, nonatomic) CMTime overrideTime;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleBufferGeneratorBatch : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)makeDataReadyWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)cancel;
@end

#ifdef __cplusplus
}
#endif

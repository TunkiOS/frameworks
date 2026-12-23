#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutput.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVCaptureDataOutputSynchronizerInternal;
@class AVCaptureSynchronizedDataCollection;
@protocol AVCaptureDataOutputSynchronizerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureDataOutputSynchronizer : NSObject {
@private
    AVCaptureDataOutputSynchronizerInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithDataOutputs:(nonnull NSArray<AVCaptureOutput *> *)dataOutputs;
@property (readonly, retain) NSArray<AVCaptureOutput *> * _Nonnull dataOutputs;
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVCaptureDataOutputSynchronizerDelegate>)delegate queue:(nullable dispatch_queue_t)delegateCallbackQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureDataOutputSynchronizerDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateCallbackQueue;
@end

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos)
@protocol AVCaptureDataOutputSynchronizerDelegate <NSObject>
- (void)dataOutputSynchronizer:(nonnull AVCaptureDataOutputSynchronizer *)synchronizer didOutputSynchronizedDataCollection:(nonnull AVCaptureSynchronizedDataCollection *)synchronizedDataCollection;
@end

@class AVCaptureSynchronizedData;
@class AVCaptureSynchronizedDataCollectionInternal;

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureSynchronizedDataCollection : NSObject <NSFastEnumeration> {
@private
    AVCaptureSynchronizedDataCollectionInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable AVCaptureSynchronizedData *)synchronizedDataForCaptureOutput:(nonnull AVCaptureOutput *)captureOutput;
- (nullable AVCaptureSynchronizedData *)objectForKeyedSubscript:(nonnull AVCaptureOutput *)key;
@property (readonly) NSUInteger count;
@end

@class AVCaptureSynchronizedDataInternal;

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureSynchronizedData : NSObject {
@private
    AVCaptureSynchronizedDataInternal *_synchronizedDataInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) CMTime timestamp;
@end

@class AVCaptureSynchronizedSampleBufferDataInternal;

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureSynchronizedSampleBufferData : AVCaptureSynchronizedData {
@private
    AVCaptureSynchronizedSampleBufferDataInternal *_internal;
}
@property (readonly) CMSampleBufferRef _Nonnull sampleBuffer;
@property (readonly) BOOL sampleBufferWasDropped;
@property (readonly) AVCaptureOutputDataDroppedReason droppedReason;
@end

@class AVCaptureSynchronizedMetadataObjectDataInternal;

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureSynchronizedMetadataObjectData : AVCaptureSynchronizedData {
@private
    AVCaptureSynchronizedMetadataObjectDataInternal *_internal;
}
@property (readonly) NSArray<AVMetadataObject *> * _Nonnull metadataObjects;
@end

@class AVCaptureSynchronizedDepthDataInternal;

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureSynchronizedDepthData : AVCaptureSynchronizedData {
@private
    AVCaptureSynchronizedDepthDataInternal *_internal;
}
@property (readonly) AVDepthData * _Nonnull depthData;
@property (readonly) BOOL depthDataWasDropped;
@property (readonly) AVCaptureOutputDataDroppedReason droppedReason;
@end

#ifdef __cplusplus
}
#endif

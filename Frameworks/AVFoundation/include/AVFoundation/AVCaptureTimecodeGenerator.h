#pragma once
#include <os/availability.h>
#include <CoreMedia/CMSampleBuffer.h>
#include <CoreMedia/CMTime.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

struct AVCaptureTimecode;
typedef struct AVCaptureTimecode AVCaptureTimecode;
enum __attribute__((enum_extensibility(open))) AVCaptureTimecodeSourceType : NSInteger;
typedef enum AVCaptureTimecodeSourceType AVCaptureTimecodeSourceType;

enum __attribute__((swift_name("AVCaptureTimecode.SourceType"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureTimecodeSourceType : NSInteger {
    AVCaptureTimecodeSourceTypeFrameCount __attribute__((swift_name("frameCount"))) = 0,
    AVCaptureTimecodeSourceTypeRealTimeClock __attribute__((swift_name("realTimeClock"))) = 1,
    AVCaptureTimecodeSourceTypeExternal __attribute__((swift_name("external"))) = 2
};
#else
typedef NSInteger AVCaptureTimecodeSourceType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));

enum __attribute__((swift_name("AVCaptureTimecode.SourceType"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) {
    AVCaptureTimecodeSourceTypeFrameCount __attribute__((swift_name("frameCount"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    AVCaptureTimecodeSourceTypeRealTimeClock __attribute__((swift_name("realTimeClock"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    AVCaptureTimecodeSourceTypeExternal __attribute__((swift_name("external"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AVCaptureTimecodeGeneratorSynchronizationStatus : NSInteger;
typedef enum AVCaptureTimecodeGeneratorSynchronizationStatus AVCaptureTimecodeGeneratorSynchronizationStatus;

enum __attribute__((swift_name("AVCaptureTimecodeGenerator.SynchronizationStatus"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureTimecodeGeneratorSynchronizationStatus : NSInteger {
    AVCaptureTimecodeGeneratorSynchronizationStatusUnknown = 0,
    AVCaptureTimecodeGeneratorSynchronizationStatusSourceSelected = 1,
    AVCaptureTimecodeGeneratorSynchronizationStatusSynchronizing = 2,
    AVCaptureTimecodeGeneratorSynchronizationStatusSynchronized = 3,
    AVCaptureTimecodeGeneratorSynchronizationStatusTimedOut = 4,
    AVCaptureTimecodeGeneratorSynchronizationStatusSourceUnavailable = 5,
    AVCaptureTimecodeGeneratorSynchronizationStatusSourceUnsupported = 6,
    AVCaptureTimecodeGeneratorSynchronizationStatusNotRequired = 7
};
#else
typedef NSInteger AVCaptureTimecodeGeneratorSynchronizationStatus API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));

enum __attribute__((swift_name("AVCaptureTimecodeGenerator.SynchronizationStatus"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) {
    AVCaptureTimecodeGeneratorSynchronizationStatusUnknown API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 0,
    AVCaptureTimecodeGeneratorSynchronizationStatusSourceSelected API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 1,
    AVCaptureTimecodeGeneratorSynchronizationStatusSynchronizing API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 2,
    AVCaptureTimecodeGeneratorSynchronizationStatusSynchronized API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 3,
    AVCaptureTimecodeGeneratorSynchronizationStatusTimedOut API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 4,
    AVCaptureTimecodeGeneratorSynchronizationStatusSourceUnavailable API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 5,
    AVCaptureTimecodeGeneratorSynchronizationStatusSourceUnsupported API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 6,
    AVCaptureTimecodeGeneratorSynchronizationStatusNotRequired API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) = 7
};
#endif
#ifdef __OBJC__

__attribute__((swift_name("AVCaptureTimecode.Source"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureTimecodeSource : NSObject <NSCopying>
@property (readonly, copy, nonatomic, nonnull) NSString *displayName;
@property (readonly, assign, nonatomic) AVCaptureTimecodeSourceType type;
@property (readonly, copy, nonatomic) NSUUID * _Nonnull uuid;
@end

struct API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos) AVCaptureTimecode {
    uint8_t hours;
    uint8_t minutes;
    uint8_t seconds;
    uint8_t frames;
    uint32_t userBits;
    CMTime frameDuration;
    AVCaptureTimecodeSourceType sourceType API_UNAVAILABLE(visionos, watchos);
};
CMSampleBufferRef _Nullable AVCaptureTimecodeCreateMetadataSampleBufferAssociatedWithPresentationTimeStamp(AVCaptureTimecode timecode, CMTime presentationTimeStamp) __attribute__((swift_name("AVCaptureTimecode.createMetadataSampleBuffer(from:associatedWithPresentationTimeStamp:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
#else
CMSampleBufferRef _Nullable AVCaptureTimecodeCreateMetadataSampleBufferAssociatedWithPresentationTimeStamp(int timecode, CMTime presentationTimeStamp) __attribute__((swift_name("AVCaptureTimecode.createMetadataSampleBuffer(from:associatedWithPresentationTimeStamp:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
#endif
#ifdef __OBJC__
CMSampleBufferRef _Nullable AVCaptureTimecodeCreateMetadataSampleBufferForDuration(AVCaptureTimecode timecode, CMTime duration) __attribute__((swift_name("AVCaptureTimecode.createMetadataSampleBuffer(from:forDuration:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
#else
CMSampleBufferRef _Nullable AVCaptureTimecodeCreateMetadataSampleBufferForDuration(int timecode, CMTime duration) __attribute__((swift_name("AVCaptureTimecode.createMetadataSampleBuffer(from:forDuration:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
#endif
#ifdef __OBJC__
AVCaptureTimecode AVCaptureTimecodeAdvancedByFrames(AVCaptureTimecode timecode, int64_t framesToAdd) __attribute__((swift_name("AVCaptureTimecode.advanced(_:by:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
#else
int AVCaptureTimecodeAdvancedByFrames(int timecode, int64_t framesToAdd) __attribute__((swift_name("AVCaptureTimecode.advanced(_:by:)"))) API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);
#endif
#ifdef __OBJC__
@class AVCaptureTimecodeGenerator;

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@protocol AVCaptureTimecodeGeneratorDelegate <NSObject>
- (void)timecodeGenerator:(nonnull AVCaptureTimecodeGenerator *)generator didReceiveUpdate:(AVCaptureTimecode)timecode fromSource:(nonnull AVCaptureTimecodeSource *)source;
- (void)timecodeGenerator:(nonnull AVCaptureTimecodeGenerator *)generator transitionedToSynchronizationStatus:(AVCaptureTimecodeGeneratorSynchronizationStatus)synchronizationStatus forSource:(nonnull AVCaptureTimecodeSource *)source;
- (void)timecodeGenerator:(nonnull AVCaptureTimecodeGenerator *)generator didUpdateAvailableSources:(nonnull NSArray<AVCaptureTimecodeSource *> *)availableSources;
@end

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVCaptureTimecodeGenerator : NSObject
@property (readonly, copy, atomic) NSArray<AVCaptureTimecodeSource *> * _Nonnull availableSources;
@property (readonly, nonatomic) AVCaptureTimecodeSource * _Nonnull currentSource;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureTimecodeGeneratorDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateCallbackQueue;
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVCaptureTimecodeGeneratorDelegate>)delegate queue:(nullable dispatch_queue_t)callbackQueue;
@property (nonatomic) NSTimeInterval synchronizationTimeout;
@property (nonatomic) NSTimeInterval timecodeAlignmentOffset;
@property (nonatomic) CMTime timecodeFrameDuration;
- (void)startSynchronizationWithTimecodeSource:(nonnull AVCaptureTimecodeSource *)source __attribute__((swift_name("startSynchronization(source:)")));
- (AVCaptureTimecode)generateInitialTimecode;
@property (readonly, nonatomic, class) AVCaptureTimecodeSource * _Nonnull frameCountSource;
@property (readonly, nonatomic, class) AVCaptureTimecodeSource * _Nonnull realTimeClockSource;
@end

#endif

#ifdef __cplusplus
}
#endif

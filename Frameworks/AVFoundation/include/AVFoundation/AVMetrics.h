#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVContentKeySession.h>
#import <AVFoundation/AVAssetVariant.h>

@class AVMetricEvent;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0))
@protocol AVMetricEventStreamPublisher
@end

__attribute__((swift_private))
API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0))
@protocol AVMetricEventStreamSubscriber
- (void)publisher:(nonnull id<AVMetricEventStreamPublisher>)publisher didReceiveEvent:(nonnull AVMetricEvent *)event;
@end

__attribute__((swift_private)) API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricEventStream : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)eventStream;
- (BOOL)addPublisher:(nonnull id<AVMetricEventStreamPublisher>)publisher;
- (BOOL)setSubscriber:(nonnull id<AVMetricEventStreamSubscriber>)subscriber queue:(nullable dispatch_queue_t)queue;
- (void)subscribeToMetricEvent:(nonnull Class)metricEventClass;
- (void)subscribeToMetricEvents:(nonnull NSArray<Class> *)metricEventClasses;
- (void)subscribeToAllMetricEvents;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricEvent : NSObject <NSSecureCoding>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) NSDate * _Nonnull date;
@property (readonly) CMTime mediaTime;
@property (readonly, nullable) NSString *sessionID;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricErrorEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) BOOL didRecover;
/// Why it failed. Nil unless the status says that it did.
@property (readonly) NSError * _Nonnull error;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricMediaResourceRequestEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) NSURL *url;
@property (readonly, nullable) NSString *serverAddress;
@property (readonly) NSDate * _Nonnull requestStartTime;
@property (readonly) NSDate * _Nonnull requestEndTime;
@property (readonly) NSDate * _Nonnull responseStartTime;
@property (readonly) NSDate * _Nonnull responseEndTime;
@property (readonly) NSRange byteRange;
@property (readonly, getter=wasReadFromCache) BOOL readFromCache;
@property (readonly, nullable) AVMetricErrorEvent *errorEvent;
@property (readonly, nullable) NSURLSessionTaskMetrics *networkTransactionMetrics;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricHLSPlaylistRequestEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) NSURL *url;
@property (readonly) BOOL isMultivariantPlaylist;
@property (readonly) AVMediaType _Nonnull mediaType;
@property (readonly, nullable) AVMetricMediaResourceRequestEvent *mediaResourceRequestEvent;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricHLSMediaSegmentRequestEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) NSURL *url;
@property (readonly) BOOL isMapSegment;
@property (readonly) AVMediaType _Nonnull mediaType;
@property (readonly) NSRange byteRange;
@property (readonly) NSURL * _Nonnull indexFileURL;
@property (readonly) NSTimeInterval segmentDuration;
@property (readonly, nullable) AVMetricMediaResourceRequestEvent *mediaResourceRequestEvent;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricContentKeyRequestEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) AVContentKeySpecifier * _Nonnull contentKeySpecifier;
@property (readonly) AVMediaType _Nonnull mediaType;
@property (readonly) BOOL isClientInitiated;
@property (readonly, nullable) AVMetricMediaResourceRequestEvent *mediaResourceRequestEvent;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemLikelyToKeepUpEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) AVAssetVariant *variant;
@property (readonly) NSTimeInterval timeTaken;
@property (readonly, nonnull) NSArray<NSValue *> *loadedTimeRanges __attribute__((swift_private));
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemInitialLikelyToKeepUpEvent : AVMetricPlayerItemLikelyToKeepUpEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) NSArray<AVMetricHLSPlaylistRequestEvent *> * _Nonnull playlistRequestEvents;
@property (readonly) NSArray<AVMetricHLSMediaSegmentRequestEvent *> * _Nonnull mediaSegmentRequestEvents;
@property (readonly) NSArray<AVMetricContentKeyRequestEvent *> * _Nonnull contentKeyRequestEvents;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemRateChangeEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) double rate;
@property (readonly) double previousRate;
@property (readonly, nullable) AVAssetVariant *variant;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemStallEvent : AVMetricPlayerItemRateChangeEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemSeekEvent : AVMetricPlayerItemRateChangeEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemSeekDidCompleteEvent : AVMetricPlayerItemRateChangeEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) BOOL didSeekInBuffer;
@end

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AVMetricMediaRendition : NSObject <NSSecureCoding>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) NSString *stableID;
@property (readonly, nullable) NSURL *URL;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemVariantSwitchEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) AVAssetVariant *fromVariant;
@property (readonly) AVAssetVariant * _Nonnull toVariant;
@property (readonly, nonnull) NSArray<NSValue *> *loadedTimeRanges __attribute__((swift_private));
@property (readonly) AVMetricMediaRendition * _Nonnull videoRendition API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly) AVMetricMediaRendition * _Nonnull audioRendition API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly) AVMetricMediaRendition * _Nonnull subtitleRendition API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly) BOOL didSucceed;
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemVariantSwitchStartEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) AVAssetVariant *fromVariant;
@property (readonly) AVAssetVariant * _Nonnull toVariant;
@property (readonly, nonnull) NSArray<NSValue *> *loadedTimeRanges __attribute__((swift_private));
@property (readonly) AVMetricMediaRendition * _Nonnull videoRendition API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly) AVMetricMediaRendition * _Nonnull audioRendition API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly) AVMetricMediaRendition * _Nonnull subtitleRendition API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

API_AVAILABLE(macos(15), ios(18), tvos(18), watchos(11), visionos(2))
@interface AVMetricPlayerItemPlaybackSummaryEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) AVMetricErrorEvent *errorEvent;
@property (readonly) NSInteger recoverableErrorCount;
@property (readonly) NSInteger stallCount;
@property (readonly) NSInteger variantSwitchCount;
@property (readonly) NSInteger playbackDuration;
@property (readonly) NSInteger mediaResourceRequestCount;
@property (readonly) NSTimeInterval timeSpentRecoveringFromStall;
@property (readonly) NSTimeInterval timeSpentInInitialStartup;
@property (readonly) NSInteger timeWeightedAverageBitrate;
@property (readonly) NSInteger timeWeightedPeakBitrate;
@end

API_AVAILABLE(macos(26), ios(26), tvos(26), watchos(26), visionos(26))
@interface AVMetricDownloadSummaryEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nullable) AVMetricErrorEvent *errorEvent;
@property (readonly) NSInteger recoverableErrorCount;
@property (readonly) NSInteger mediaResourceRequestCount;
@property (readonly) NSInteger bytesDownloadedCount;
@property (readonly) NSTimeInterval downloadDuration;
@property (readonly) NSArray<AVAssetVariant *> * _Nonnull variants;
@end

enum __attribute__((enum_extensibility(open))) AVMetricPlaybackMode : NSInteger;
typedef enum AVMetricPlaybackMode AVMetricPlaybackMode;

enum AVMetricPlaybackMode : NSInteger {
    AVMetricPlaybackModeLocal = 0,
    AVMetricPlaybackModeAirPlayVideo = 1
};

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0))
@interface AVMetricPlaybackModeSwitchEvent : AVMetricEvent
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) AVMetricPlaybackMode mode;
@end

#ifdef __cplusplus
}
#endif

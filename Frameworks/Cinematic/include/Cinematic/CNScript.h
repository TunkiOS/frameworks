#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Cinematic/Cinematic.h>

@class CNScriptChanges;
@class CNScriptFrame;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNScript : NSObject
+ (void)loadFromAsset:(nonnull AVAsset *)asset changes:(nullable CNScriptChanges *)changes progress:(nullable NSProgress *)progress completionHandler:(nonnull void (^)(CNScript * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)reloadWithChanges:(nullable CNScriptChanges *)changes;
- (nonnull CNScriptChanges *)changes;
- (nonnull CNScriptChanges *)changesTrimmedByTimeRange:(CMTimeRange)timeRange;
@property (readonly) CMTimeRange timeRange;
- (nullable CNScriptFrame *)frameAtTime:(CMTime)time tolerance:(CMTime)tolerance;
- (nonnull NSArray<CNScriptFrame *> *)framesInTimeRange:(CMTimeRange)timeRange;
- (nullable CNDecision *)decisionAtTime:(CMTime)time tolerance:(CMTime)tolerance;
- (nonnull NSArray<CNDecision *> *)decisionsInTimeRange:(CMTimeRange)timeRange;
- (nullable CNDecision *)decisionAfterTime:(CMTime)time;
- (nullable CNDecision *)decisionBeforeTime:(CMTime)time;
- (nullable CNDecision *)primaryDecisionAtTime:(CMTime)time;
- (nullable CNDecision *)secondaryDecisionAtTime:(CMTime)time;
- (CMTimeRange)timeRangeOfTransitionAfterDecision:(nonnull CNDecision *)decision;
- (CMTimeRange)timeRangeOfTransitionBeforeDecision:(nonnull CNDecision *)decision;
- (nonnull NSArray<CNDecision *> *)userDecisionsInTimeRange:(CMTimeRange)timeRange;
- (nonnull NSArray<CNDecision *> *)baseDecisionsInTimeRange:(CMTimeRange)timeRange;
- (nullable CNDetectionTrack *)detectionTrackForID:(CNDetectionID)detectionID;
- (nullable CNDetectionTrack *)detectionTrackForDecision:(nonnull CNDecision *)decision;
@property float fNumber;
- (BOOL)addUserDecision:(nonnull CNDecision *)decision;
- (BOOL)removeUserDecision:(nonnull CNDecision *)decision;
- (void)removeAllUserDecisions;
- (CNDetectionID)addDetectionTrack:(nonnull CNDetectionTrack *)detectionTrack;
- (BOOL)removeDetectionTrack:(nonnull CNDetectionTrack *)detectionTrack;
@property (readonly, strong) NSArray<CNDetectionTrack *> * _Nonnull addedDetectionTracks;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNScriptChanges : NSObject
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation;
@property (readonly) NSData * _Nonnull dataRepresentation;
@property (readonly) float fNumber;
@property (readonly) NSArray<CNDecision *> * _Nonnull userDecisions;
@property (readonly) NSArray<CNDetectionTrack *> * _Nonnull addedDetectionTracks;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNScriptFrame : NSObject <NSCopying>
@property (readonly) CMTime time;
@property (readonly) float focusDisparity;
@property (readonly, strong) CNDetection * _Nonnull focusDetection;
@property (readonly, strong) NSArray<CNDetection *> * _Nonnull allDetections;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNScriptFrame(CNExtensions)
- (nullable CNDetection *)detectionForID:(CNDetectionID)detectionID;
- (nullable CNDetection *)bestDetectionForGroupID:(CNDetectionGroupID)detectionGroupID;
@end

#ifdef __cplusplus
}
#endif

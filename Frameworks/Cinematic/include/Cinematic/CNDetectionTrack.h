#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Cinematic/CNDetection.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNDetectionTrack : NSObject <NSCopying>
@property (readonly) CNDetectionType detectionType;
@property (readonly) CNDetectionID detectionID;
@property (readonly) CNDetectionGroupID detectionGroupID;
@property (readonly, getter=isUserCreated) BOOL userCreated;
@property (readonly, getter=isDiscrete) BOOL discrete;
- (nullable CNDetection *)detectionAtOrBeforeTime:(CMTime)time;
- (nullable CNDetection *)detectionNearestTime:(CMTime)time;
- (nonnull NSArray<CNDetection *> *)detectionsInTimeRange:(CMTimeRange)timeRange;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNFixedDetectionTrack : CNDetectionTrack
- (nonnull instancetype)initWithFocusDisparity:(float)focusDisparity;
- (nonnull instancetype)initWithOriginalDetection:(nonnull CNDetection *)originalDetection;
@property (readonly) float focusDisparity;
@property (readonly, strong, nullable) CNDetection *originalDetection;
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNCustomDetectionTrack : CNDetectionTrack
- (nonnull instancetype)initWithDetections:(nonnull NSArray<CNDetection *> *)detections smooth:(BOOL)applySmoothing;
@property (readonly, strong) NSArray<CNDetection *> * _Nonnull allDetections;
@end

#ifdef __cplusplus
}
#endif

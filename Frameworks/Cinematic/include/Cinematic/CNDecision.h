#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#import <Cinematic/CNDetection.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface CNDecision : NSObject <NSCopying>
- (nonnull instancetype)initWithTime:(CMTime)time detectionID:(CNDetectionID)detectionID strong:(BOOL)isStrong;
- (nonnull instancetype)initWithTime:(CMTime)time detectionGroupID:(CNDetectionGroupID)detectionGroupID strong:(BOOL)isStrong;
@property (readonly) CMTime time;
@property (readonly) CNDetectionID detectionID;
@property (readonly) CNDetectionGroupID detectionGroupID;
@property (readonly, getter=isUserDecision) BOOL userDecision;
@property (readonly, getter=isGroupDecision) BOOL groupDecision;
@property (readonly, getter=isStrongDecision) BOOL strongDecision;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

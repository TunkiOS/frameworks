#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMFallDetectionEventUserResolution : NSInteger;
typedef enum CMFallDetectionEventUserResolution CMFallDetectionEventUserResolution API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(macos, ios, tvos);

enum __attribute__((swift_name("CMFallDetectionEvent.UserResolution"))) CMFallDetectionEventUserResolution : NSInteger {
    CMFallDetectionEventUserResolutionConfirmed,
    CMFallDetectionEventUserResolutionDismissed,
    CMFallDetectionEventUserResolutionRejected,
    CMFallDetectionEventUserResolutionUnresponsive
};

__attribute__((visibility("default"))) API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(macos, ios, tvos)
@interface CMFallDetectionEvent : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic) CMFallDetectionEventUserResolution resolution;
@end

#ifdef __cplusplus
}
#endif

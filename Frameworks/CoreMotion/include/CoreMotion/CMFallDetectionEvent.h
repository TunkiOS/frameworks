#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMFallDetectionEventUserResolution : NSInteger;
typedef enum CMFallDetectionEventUserResolution CMFallDetectionEventUserResolution API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(macos, ios, tvos);

/// What the user said about a fall.
enum __attribute__((swift_name("CMFallDetectionEvent.UserResolution"))) CMFallDetectionEventUserResolution : NSInteger {
    /// They fell.
    CMFallDetectionEventUserResolutionConfirmed,
    /// They put the question away.
    CMFallDetectionEventUserResolutionDismissed,
    /// They didn't fall.
    CMFallDetectionEventUserResolutionRejected,
    /// Nothing.
    CMFallDetectionEventUserResolutionUnresponsive
};

/// A fall.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(macos, ios, tvos)
@interface CMFallDetectionEvent : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// When it was.
@property (readonly, nonatomic) NSDate * _Nonnull date;
/// What the user said.
@property (readonly, nonatomic) CMFallDetectionEventUserResolution resolution;
@end

#ifdef __cplusplus
}
#endif

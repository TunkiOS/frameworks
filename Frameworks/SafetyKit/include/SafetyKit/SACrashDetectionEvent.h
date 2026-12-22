#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocation.h>
#import <SafetyKit/SABase.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SACrashDetectionEventResponse : NSInteger;
typedef enum SACrashDetectionEventResponse SACrashDetectionEventResponse;

enum __attribute__((swift_name("SACrashDetectionEvent.Response"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos) SACrashDetectionEventResponse : NSInteger {
    SACrashDetectionEventResponseAttempted,
    SACrashDetectionEventResponseDisabled
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos)
@interface SACrashDetectionEvent : NSObject <NSSecureCoding, NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic) SACrashDetectionEventResponse response;
@property (readonly, nonatomic, nullable) CLLocation *location;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVCustomDeviceRoute;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVCustomRoutingEventReason : NSInteger;
typedef enum AVCustomRoutingEventReason AVCustomRoutingEventReason;

enum AVCustomRoutingEventReason : NSInteger {
    AVCustomRoutingEventReasonActivate = 0,
    AVCustomRoutingEventReasonDeactivate,
    AVCustomRoutingEventReasonReactivate
};

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface AVCustomRoutingEvent : NSObject
@property (readonly, nonatomic) AVCustomRoutingEventReason reason API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic) AVCustomDeviceRoute *route API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif

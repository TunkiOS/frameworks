#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothObject : NSObject <NSCopying> {
@protected
    io_service_t mIOService;
    io_connect_t mIOConnection;
    io_iterator_t mIONotification;
}
@end

#define kBluetoothTargetDoesNotRespondToCallbackExceptionName @"BluetoothTargetDoesNotRespondToCallbackException"

#ifdef __cplusplus
}
#endif

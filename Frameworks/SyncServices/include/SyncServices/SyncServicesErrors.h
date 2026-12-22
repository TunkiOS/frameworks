#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const ISyncErrorDomain API_DEPRECATED("No longer supported.", macos(10.5, 10.7));

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.7)) {
    ISyncSessionClientAlreadySyncingError = 100,
    ISyncSessionUserCanceledSessionError = 101,
    ISyncSessionDriverRegistrationError = 200,
    ISyncSessionDriverPullFailureError = 201,
    ISyncSessionDriverFatalError = 300
};

typedef enum {
    ISyncServerDisabledReasonNone = 1000,
    ISyncServerDisabledReasonByPreference,
    ISyncServerDisabledReasonSharedNetworkHome,
    ISyncServerDisabledReasonUnresponsive,
    ISyncServerDisabledReasonUnknown
} ISyncServerDisabledReason API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidSchemaException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
__attribute__((visibility("default"))) extern NSString *const ISyncInvalidArgumentsException API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

#ifdef __cplusplus
}
#endif

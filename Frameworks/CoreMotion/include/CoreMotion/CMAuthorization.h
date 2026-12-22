#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMAuthorizationStatus : NSInteger;
typedef enum CMAuthorizationStatus CMAuthorizationStatus;

/// Whether the user lets the program have this data.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) CMAuthorizationStatus : NSInteger {
    /// The user hasn't been asked.
    CMAuthorizationStatusNotDetermined = 0,
    /// The user can't allow it.
    CMAuthorizationStatusRestricted,
    /// The user said no.
    CMAuthorizationStatusDenied,
    /// The user said yes.
    CMAuthorizationStatusAuthorized
};

#ifdef __cplusplus
}
#endif

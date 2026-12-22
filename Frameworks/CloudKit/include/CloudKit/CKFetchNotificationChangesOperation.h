#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An older class that fetched notifications. It does nothing.
__attribute__((unavailable))
@interface CKFetchNotificationChangesOperation : CKOperation
@end

#ifdef __cplusplus
}
#endif

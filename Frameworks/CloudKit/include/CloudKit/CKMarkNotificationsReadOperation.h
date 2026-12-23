#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An older class that marked notifications as read. It does nothing.
__attribute__((unavailable))
@interface CKMarkNotificationsReadOperation : CKOperation
@end

#ifdef __cplusplus
}
#endif

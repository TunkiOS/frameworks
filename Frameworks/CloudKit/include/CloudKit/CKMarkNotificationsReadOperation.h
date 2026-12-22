#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((unavailable))
@interface CKMarkNotificationsReadOperation : CKOperation
@end

#ifdef __cplusplus
}
#endif

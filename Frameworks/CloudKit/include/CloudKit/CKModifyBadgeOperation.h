#pragma once
#include <os/availability.h>
#import <CloudKit/CKOperation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An older class that changed the number on the program's icon. It does nothing.
__attribute__((unavailable))
@interface CKModifyBadgeOperation : CKOperation
@end

#ifdef __cplusplus
}
#endif

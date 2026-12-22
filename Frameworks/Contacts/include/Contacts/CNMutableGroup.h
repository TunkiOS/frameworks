#pragma once
#include <os/availability.h>
#import <Contacts/CNGroup.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNMutableGroup : CNGroup
@property (copy, atomic) NSString * _Nonnull name;
@end

#ifdef __cplusplus
}
#endif

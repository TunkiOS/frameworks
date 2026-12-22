#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0))
@interface CNFetchRequest : NSObject
@end

#ifdef __cplusplus
}
#endif

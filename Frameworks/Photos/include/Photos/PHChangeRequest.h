#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13), tvos(13))
@interface PHChangeRequest : NSObject
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a function.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4FunctionDescriptor : NSObject <NSCopying>
@end

#ifdef __cplusplus
}
#endif

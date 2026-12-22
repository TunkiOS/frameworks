#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that takes memory.
API_AVAILABLE(ios(18.0), macos(15.0))
@protocol MTLAllocation <NSObject>
/// How many bytes it takes.
@property (readonly) NSUInteger allocatedSize API_AVAILABLE(ios(18.0), macos(15.0));
@end

#ifdef __cplusplus
}
#endif

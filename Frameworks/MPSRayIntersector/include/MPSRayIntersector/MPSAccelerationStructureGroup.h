#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0))
@interface MPSAccelerationStructureGroup : NSObject
@property (readonly, nonatomic) id<MTLDevice> _Nonnull device;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device;
@end

#ifdef __cplusplus
}
#endif

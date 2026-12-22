#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZGenericMachineIdentifier : NSObject <NSCopying>
- (nonnull instancetype)init;
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation;
@property (readonly, copy) NSData * _Nonnull dataRepresentation;
@end

#ifdef __cplusplus
}
#endif

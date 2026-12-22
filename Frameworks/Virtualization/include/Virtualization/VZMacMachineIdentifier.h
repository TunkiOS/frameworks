#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZDefines.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacMachineIdentifier : NSObject <NSCopying>
- (nonnull instancetype)init;
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation;
@property (readonly, copy) NSData * _Nonnull dataRepresentation;
@end

#endif

#ifdef __cplusplus
}
#endif

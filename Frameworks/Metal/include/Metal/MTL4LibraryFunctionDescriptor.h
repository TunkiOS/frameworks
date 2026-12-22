#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTL4FunctionDescriptor.h>

@protocol MTLLibrary;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4LibraryFunctionDescriptor : MTL4FunctionDescriptor
@property (copy, atomic, nullable) NSString *name;
@property (readwrite, retain, nonatomic, nullable) id<MTLLibrary> library;
@end

#ifdef __cplusplus
}
#endif

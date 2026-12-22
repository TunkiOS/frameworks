#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTL4FunctionDescriptor.h>

@protocol MTLLibrary;

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a library function.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4LibraryFunctionDescriptor : MTL4FunctionDescriptor
/// Its name.
@property (copy, atomic, nullable) NSString *name;
/// The library.
@property (readwrite, retain, nonatomic, nullable) id<MTLLibrary> library;
@end

#ifdef __cplusplus
}
#endif

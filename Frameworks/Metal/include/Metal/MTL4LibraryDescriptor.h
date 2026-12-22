#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLTypes.h>

@class MTLCompileOptions;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4LibraryDescriptor : NSObject <NSCopying>
@property (copy, atomic, nullable) NSString *source;
@property (copy, atomic, nullable) MTLCompileOptions *options;
@property (copy, atomic, nullable) NSString *name;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXCallDirectoryExtensionContext;

#ifdef __cplusplus
extern "C" {
#endif

/// The main object of an extension that blocks and names numbers.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface CXCallDirectoryProvider : NSObject <NSExtensionRequestHandling>
/// Gives the context the numbers. Subclasses override it.
- (void)beginRequestWithExtensionContext:(nonnull CXCallDirectoryExtensionContext *)context;
@end

#ifdef __cplusplus
}
#endif

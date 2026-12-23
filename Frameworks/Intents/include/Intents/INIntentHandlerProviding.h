#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INIntent;

#ifdef __cplusplus
extern "C" {
#endif

/// Says what takes a request.
API_AVAILABLE(ios(10.0), macos(11.0), tvos(14.0), watchos(3.2))
@protocol INIntentHandlerProviding <NSObject>
/// What takes a request, or nil.
- (nullable id)handlerForIntent:(nonnull INIntent *)intent;
@end

#ifdef __cplusplus
}
#endif

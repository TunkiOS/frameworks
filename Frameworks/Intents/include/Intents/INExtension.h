#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INIntentHandlerProviding.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Where an extension for requests begins.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INExtension : NSObject <INIntentHandlerProviding>
@end

#ifdef __cplusplus
}
#endif

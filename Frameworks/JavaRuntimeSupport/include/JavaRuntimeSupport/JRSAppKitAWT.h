#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#define JRSAppNameKey @"JRSAppNameKey"
#define JRSAppIsCommandLineKey @"JRSAppIsCommandLineKey"
#define JRSAppIsUIElementKey @"JRSAppIsUIElementKey"
#define JRSAppIsBackgroundOnlyKey @"JRSAppIsBackgroundOnlyKey"

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios)
@interface JRSAppKitAWT : NSObject
+ (id<NSApplicationDelegate>)awtAppDelegate API_UNAVAILABLE(ios);
+ (void)registerAWTAppWithOptions:(NSDictionary *)options API_UNAVAILABLE(ios);
+ (BOOL)markAppIsDaemon API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif

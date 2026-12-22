#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios)
@interface JRSDrag : NSObject
+ (NSDragOperation)currentAllowableActions API_UNAVAILABLE(ios);
+ (NSUInteger)currentModifiers API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif

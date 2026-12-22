#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14.4))
@interface SFSafariExtension : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)getBaseURIWithCompletionHandler:(nonnull void (^)(NSURL * _Nullable))completionHandler;
@end

#endif

#ifdef __cplusplus
}
#endif

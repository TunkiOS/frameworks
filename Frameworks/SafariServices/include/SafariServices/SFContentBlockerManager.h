#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <SafariServices/SFError.h>

@class SFContentBlockerState;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFContentBlockerManager : NSObject
+ (void)reloadContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
+ (void)getStateOfContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(SFContentBlockerState * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

#endif

#ifdef __cplusplus
}
#endif

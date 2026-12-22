#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEExtensionManager : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)reloadContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
+ (void)reloadVisibleMessagesWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif

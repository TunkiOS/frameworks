#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(11.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INShortcut : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, atomic, nullable) INIntent *intent;
@property (readonly, atomic, strong, nullable) NSUserActivity *userActivity;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithIntent:(nonnull INIntent *)intent;
- (nonnull instancetype)initWithUserActivity:(nonnull NSUserActivity *)userActivity;
@end

#ifdef __cplusplus
}
#endif

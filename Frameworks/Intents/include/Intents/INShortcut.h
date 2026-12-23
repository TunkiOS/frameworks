#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can be done with a phrase.
API_AVAILABLE(ios(12.0), macos(11.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INShortcut : NSObject <NSSecureCoding, NSCopying>
/// The request.
@property (readonly, copy, atomic, nullable) INIntent *intent;
/// What the app opens with.
@property (readonly, atomic, strong, nullable) NSUserActivity *userActivity;
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one with its intent.
- (nullable instancetype)initWithIntent:(nonnull INIntent *)intent;
/// Makes one with its user activity.
- (nonnull instancetype)initWithUserActivity:(nonnull NSUserActivity *)userActivity;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INMessageReactionType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An answer to a message in one sign.
API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0)) API_UNAVAILABLE(tvos)
@interface INMessageReaction : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithReactionType:(INMessageReactionType)reactionType reactionDescription:(nullable NSString *)reactionDescription emoji:(nullable NSString *)emoji __attribute__((objc_designated_initializer));
/// The reaction type.
@property (readonly, assign, atomic) INMessageReactionType reactionType;
/// The reaction description.
@property (readonly, copy, atomic, nullable) NSString *reactionDescription;
/// The emoji.
@property (readonly, copy, atomic, nullable) NSString *emoji;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INMessageReactionType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0)) API_UNAVAILABLE(tvos)
@interface INMessageReaction : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithReactionType:(INMessageReactionType)reactionType reactionDescription:(nullable NSString *)reactionDescription emoji:(nullable NSString *)emoji __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INMessageReactionType reactionType;
@property (readonly, copy, atomic, nullable) NSString *reactionDescription;
@property (readonly, copy, atomic, nullable) NSString *emoji;
@end

#ifdef __cplusplus
}
#endif

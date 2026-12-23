#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INStickerType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A sticker.
API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0)) API_UNAVAILABLE(tvos)
@interface INSticker : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithType:(INStickerType)type emoji:(nullable NSString *)emoji __attribute__((objc_designated_initializer));
/// What kind it is.
@property (readonly, assign, atomic) INStickerType type;
/// The emoji.
@property (readonly, copy, atomic, nullable) NSString *emoji;
@end

#ifdef __cplusplus
}
#endif

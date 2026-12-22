#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INStickerType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0)) API_UNAVAILABLE(tvos)
@interface INSticker : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithType:(INStickerType)type emoji:(nullable NSString *)emoji __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INStickerType type;
@property (readonly, copy, atomic, nullable) NSString *emoji;
@end

#ifdef __cplusplus
}
#endif

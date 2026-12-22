#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStickerType : NSInteger;
typedef enum INStickerType INStickerType;

/// The kinds of stickers.
enum API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0)) API_UNAVAILABLE(tvos) INStickerType : NSInteger {
    /// It isn't known.
    INStickerTypeUnknown = 0,
    /// Emoji.
    INStickerTypeEmoji,
    /// Generic.
    INStickerTypeGeneric
};

#ifdef __cplusplus
}
#endif

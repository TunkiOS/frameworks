#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INMediaItemType.h>

@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), watchos(5.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaItem : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier title:(nullable NSString *)title type:(INMediaItemType)type artwork:(nullable INImage *)artwork artist:(nullable NSString *)artist __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.0), watchos(6.0));
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier title:(nullable NSString *)title type:(INMediaItemType)type artwork:(nullable INImage *)artwork;
@property (readonly, copy, atomic, nullable) NSString *identifier;
@property (readonly, copy, atomic, nullable) NSString *title;
@property (readonly, assign, atomic) INMediaItemType type;
@property (readonly, copy, atomic, nullable) INImage *artwork;
@property (readonly, copy, atomic, nullable) NSString *artist API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif

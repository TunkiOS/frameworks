#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INSpeakable.h>
#import <Intents/INSpeakableString.h>
#import <Intents/INImage.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(11.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INObject : NSObject <INSpeakable, NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString pronunciationHint:(nullable NSString *)pronunciationHint __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString;
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString subtitleString:(nullable NSString *)subtitleString displayImage:(nullable INImage *)displayImage __attribute__((swift_name("init(identifier:display:subtitle:image:)"))) API_AVAILABLE(ios(14.0), watchos(7.0));
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier displayString:(nonnull NSString *)displayString pronunciationHint:(nullable NSString *)pronunciationHint subtitleString:(nullable NSString *)subtitleString displayImage:(nullable INImage *)displayImage __attribute__((swift_name("init(identifier:display:pronunciationHint:subtitle:image:)"))) API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readonly, atomic, strong, nullable) NSString *identifier;
@property (readonly, copy, atomic) NSString * _Nonnull displayString;
@property (readonly, atomic, strong, nullable) NSString *pronunciationHint;
@property (readwrite, copy, atomic, nullable) NSString *subtitleString API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, atomic, strong, nullable) INImage *displayImage API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, atomic, strong, nullable) NSArray<INSpeakableString *> *alternativeSpeakableMatches API_AVAILABLE(ios(13.0), watchos(6.0));
@end

#ifdef __cplusplus
}
#endif

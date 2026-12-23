#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INShortcut;

#ifdef __cplusplus
extern "C" {
#endif

/// A phrase of the user's and what it does.
API_AVAILABLE(ios(12.0), macos(12.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INVoiceShortcut : NSObject <NSSecureCoding, NSCopying>
/// What tells it from others.
@property (readonly, atomic, strong) NSUUID * _Nonnull identifier;
/// The invocation phrase.
@property (readonly, copy, atomic) NSString * _Nonnull invocationPhrase;
/// The shortcut.
@property (readonly, copy, atomic) INShortcut * _Nonnull shortcut;
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

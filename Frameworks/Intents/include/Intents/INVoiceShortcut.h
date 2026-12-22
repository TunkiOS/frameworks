#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INShortcut;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), macos(12.0), watchos(5.0)) API_UNAVAILABLE(tvos)
@interface INVoiceShortcut : NSObject <NSSecureCoding, NSCopying>
@property (readonly, atomic, strong) NSUUID * _Nonnull identifier;
@property (readonly, copy, atomic) NSString * _Nonnull invocationPhrase;
@property (readonly, copy, atomic) INShortcut * _Nonnull shortcut;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

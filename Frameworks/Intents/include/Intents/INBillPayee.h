#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INSpeakableString;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INBillPayee : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithNickname:(nonnull INSpeakableString *)nickname number:(nullable NSString *)number organizationName:(nullable INSpeakableString *)organizationName __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *nickname;
@property (readonly, copy, atomic, nullable) NSString *accountNumber;
@property (readonly, copy, atomic, nullable) INSpeakableString *organizationName;
@end

#ifdef __cplusplus
}
#endif

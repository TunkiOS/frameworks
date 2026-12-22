#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASGeneratedPasswordKind.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos)
@interface ASGeneratedPassword : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) ASGeneratedPasswordKind _Nonnull kind;
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
@property (readonly, nonatomic) NSString * _Nonnull value;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithKind:(nonnull ASGeneratedPasswordKind)kind value:(nonnull NSString *)value;
@end

#ifdef __cplusplus
}
#endif

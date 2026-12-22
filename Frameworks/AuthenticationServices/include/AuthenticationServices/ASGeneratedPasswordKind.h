#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *ASGeneratedPasswordKind API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos) __attribute__((swift_wrapper(struct))) __attribute__((swift_name("ASGeneratedPassword.Kind")));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos) extern const ASGeneratedPasswordKind _Nonnull ASGeneratedPasswordKindStrong;
API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos) extern const ASGeneratedPasswordKind _Nonnull ASGeneratedPasswordKindAlphanumeric;
API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos) extern const ASGeneratedPasswordKind _Nonnull ASGeneratedPasswordKindPassphrase;

#ifdef __cplusplus
}
#endif

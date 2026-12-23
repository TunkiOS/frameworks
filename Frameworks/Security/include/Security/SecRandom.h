#pragma once
#include <os/availability.h>
#include <Security/SecBase.h>
#include <stdint.h>
#include <sys/types.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __SecRandom;
typedef const struct __SecRandom *SecRandomRef;
extern const SecRandomRef kSecRandomDefault API_AVAILABLE(macos(10.7));
/// Fills memory with random bytes that nobody can guess.
int SecRandomCopyBytes(SecRandomRef _Nullable rnd, size_t count, void * _Nonnull bytes) __attribute__((warn_unused_result(""))) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif

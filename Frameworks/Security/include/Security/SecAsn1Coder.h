#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <sys/types.h>
#include <Security/SecAsn1Types.h>
#include <Security/SecBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct SecAsn1Coder;
typedef struct SecAsn1Coder *SecAsn1CoderRef API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1CoderCreate(SecAsn1CoderRef _Nullable * _Nonnull coder) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1CoderRelease(SecAsn1CoderRef _Nonnull coder) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1Decode(SecAsn1CoderRef _Nonnull coder, const void * _Nonnull src, size_t len, const SecAsn1Template * _Nonnull templates, void * _Nonnull dest) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1DecodeData(SecAsn1CoderRef _Nonnull coder, const SecAsn1Item * _Nonnull src, const SecAsn1Template * _Nonnull templ, void * _Nonnull dest) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1EncodeItem(SecAsn1CoderRef _Nonnull coder, const void * _Nonnull src, const SecAsn1Template * _Nonnull templates, SecAsn1Item * _Nonnull dest) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
void * _Nonnull SecAsn1Malloc(SecAsn1CoderRef _Nonnull coder, size_t len) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1AllocItem(SecAsn1CoderRef _Nonnull coder, SecAsn1Item * _Nonnull item, size_t len) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1AllocCopy(SecAsn1CoderRef _Nonnull coder, const void * _Nonnull src, size_t len, SecAsn1Item * _Nonnull dest) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
OSStatus SecAsn1AllocCopyItem(SecAsn1CoderRef _Nonnull coder, const SecAsn1Item * _Nonnull src, SecAsn1Item * _Nonnull dest) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);
bool SecAsn1OidCompare(const SecAsn1Oid * _Nonnull oid1, const SecAsn1Oid * _Nonnull oid2) API_DEPRECATED("No longer supported.", macos(10.0, 12.0)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
#endif

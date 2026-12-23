#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kSecTransformErrorDomain;
extern const CFStringRef _Nonnull kSecTransformPreviousErrorKey;
extern const CFStringRef _Nonnull kSecTransformAbortOriginatorKey;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) : CFIndex {
    kSecTransformErrorAttributeNotFound = 1,
    kSecTransformErrorInvalidOperation = 2,
    kSecTransformErrorNotInitializedCorrectly = 3,
    kSecTransformErrorMoreThanOneOutput = 4,
    kSecTransformErrorInvalidInputDictionary = 5,
    kSecTransformErrorInvalidAlgorithm = 6,
    kSecTransformErrorInvalidLength = 7,
    kSecTransformErrorInvalidType = 8,
    kSecTransformErrorInvalidInput = 10,
    kSecTransformErrorNameAlreadyRegistered = 11,
    kSecTransformErrorUnsupportedAttribute = 12,
    kSecTransformOperationNotSupportedOnGroup = 13,
    kSecTransformErrorMissingParameter = 14,
    kSecTransformErrorInvalidConnection = 15,
    kSecTransformTransformIsExecuting = 16,
    kSecTransformInvalidOverride = 17,
    kSecTransformTransformIsNotRegistered = 18,
    kSecTransformErrorAbortInProgress = 19,
    kSecTransformErrorAborted = 20,
    kSecTransformInvalidArgument = 21
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) {
    kSecTransformErrorAttributeNotFound = 1,
    kSecTransformErrorInvalidOperation = 2,
    kSecTransformErrorNotInitializedCorrectly = 3,
    kSecTransformErrorMoreThanOneOutput = 4,
    kSecTransformErrorInvalidInputDictionary = 5,
    kSecTransformErrorInvalidAlgorithm = 6,
    kSecTransformErrorInvalidLength = 7,
    kSecTransformErrorInvalidType = 8,
    kSecTransformErrorInvalidInput = 10,
    kSecTransformErrorNameAlreadyRegistered = 11,
    kSecTransformErrorUnsupportedAttribute = 12,
    kSecTransformOperationNotSupportedOnGroup = 13,
    kSecTransformErrorMissingParameter = 14,
    kSecTransformErrorInvalidConnection = 15,
    kSecTransformTransformIsExecuting = 16,
    kSecTransformInvalidOverride = 17,
    kSecTransformTransformIsNotRegistered = 18,
    kSecTransformErrorAbortInProgress = 19,
    kSecTransformErrorAborted = 20,
    kSecTransformInvalidArgument = 21
};
#endif
typedef CFTypeRef SecTransformRef API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef CFTypeRef SecGroupTransformRef API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeID SecTransformGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeID SecGroupTransformGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformInputAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformOutputAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformDebugAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformTransformName API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformAbortAttributeName API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern SecTransformRef _Nullable SecTransformCreateFromExternalRepresentation(CFDictionaryRef _Nonnull dictionary, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFDictionaryRef _Nonnull SecTransformCopyExternalRepresentation(SecTransformRef _Nonnull transformRef) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern SecGroupTransformRef _Nonnull SecTransformCreateGroupTransform(void) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern SecGroupTransformRef _Nullable SecTransformConnectTransforms(SecTransformRef _Nonnull sourceTransformRef, CFStringRef _Nonnull sourceAttributeName, SecTransformRef _Nonnull destinationTransformRef, CFStringRef _Nonnull destinationAttributeName, SecGroupTransformRef _Nonnull group, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern Boolean SecTransformSetAttribute(SecTransformRef _Nonnull transformRef, CFStringRef _Nonnull key, CFTypeRef _Nonnull value, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeRef _Nullable SecTransformGetAttribute(SecTransformRef _Nonnull transformRef, CFStringRef _Nonnull key) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern SecTransformRef _Nullable SecTransformFindByName(SecGroupTransformRef _Nonnull transform, CFStringRef _Nonnull name) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
__attribute__((cf_returns_retained)) extern CFTypeRef _Nonnull SecTransformExecute(SecTransformRef _Nonnull transformRef, CFErrorRef _Nullable * _Nullable errorRef) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef void (^SecMessageBlock)(CFTypeRef _Nullable, CFErrorRef _Nullable, Boolean);
extern void SecTransformExecuteAsync(SecTransformRef _Nonnull transformRef, dispatch_queue_t _Nonnull deliveryQueue, SecMessageBlock _Nonnull deliveryBlock) API_DEPRECATED("No longer supported.", macos(10.7, 12.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif

#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <os/availability.h>
#include <Security/SecTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) SecTransformMetaAttributeType : CFIndex;
typedef enum SecTransformMetaAttributeType SecTransformMetaAttributeType;

enum API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) SecTransformMetaAttributeType : CFIndex {
    kSecTransformMetaAttributeValue,
    kSecTransformMetaAttributeName,
    kSecTransformMetaAttributeRef,
    kSecTransformMetaAttributeRequired,
    kSecTransformMetaAttributeRequiresOutboundConnection,
    kSecTransformMetaAttributeDeferred,
    kSecTransformMetaAttributeStream,
    kSecTransformMetaAttributeCanCycle,
    kSecTransformMetaAttributeExternalize,
    kSecTransformMetaAttributeHasOutboundConnections,
    kSecTransformMetaAttributeHasInboundConnection
};
#else
typedef CFIndex SecTransformMetaAttributeType;

enum API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst) {
    kSecTransformMetaAttributeValue,
    kSecTransformMetaAttributeName,
    kSecTransformMetaAttributeRef,
    kSecTransformMetaAttributeRequired,
    kSecTransformMetaAttributeRequiresOutboundConnection,
    kSecTransformMetaAttributeDeferred,
    kSecTransformMetaAttributeStream,
    kSecTransformMetaAttributeCanCycle,
    kSecTransformMetaAttributeExternalize,
    kSecTransformMetaAttributeHasOutboundConnections,
    kSecTransformMetaAttributeHasInboundConnection
};
#endif
typedef CFTypeRef SecTransformAttributeRef API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef CFTypeRef SecTransformStringOrAttributeRef API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef CFTypeRef _Nullable (^SecTransformActionBlock)(void) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef CFTypeRef _Nullable (^SecTransformAttributeActionBlock)(SecTransformAttributeRef _Nonnull, CFTypeRef _Nonnull) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef CFTypeRef _Nullable (^SecTransformDataBlock)(CFTypeRef _Nonnull);
typedef CFErrorRef _Nullable (^SecTransformInstanceBlock)(void);
struct OpaqueSecTransformImplementation;
typedef const struct OpaqueSecTransformImplementation *SecTransformImplementationRef;
extern CFErrorRef _Nullable SecTransformSetAttributeAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformStringOrAttributeRef _Nullable attribute, SecTransformAttributeActionBlock _Nonnull newAction) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFErrorRef _Nullable SecTransformSetDataAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformDataBlock _Nonnull newAction) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFErrorRef _Nullable SecTransformSetTransformAction(SecTransformImplementationRef _Nonnull ref, CFStringRef _Nonnull action, SecTransformActionBlock _Nonnull newAction) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeRef _Nullable SecTranformCustomGetAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, SecTransformMetaAttributeType type) API_DEPRECATED("No longer supported.", macos(10.7, 10.8));
extern CFTypeRef _Nullable SecTransformCustomGetAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, SecTransformMetaAttributeType type) asm("_SecTranformCustomGetAttribute") API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeRef _Nullable SecTransformCustomSetAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, SecTransformMetaAttributeType type, CFTypeRef _Nullable value) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeRef _Nullable SecTransformPushbackAttribute(SecTransformImplementationRef _Nonnull ref, SecTransformStringOrAttributeRef _Nonnull attribute, CFTypeRef _Nonnull value) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
typedef SecTransformInstanceBlock _Nonnull (*SecTransformCreateFP)(CFStringRef _Nonnull, SecTransformRef _Nonnull, SecTransformImplementationRef _Nonnull) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionCanExecute API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionStartingExecution API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionFinalize API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionExternalizeExtraData API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionProcessData API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionInternalizeExtraData API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionAttributeNotification API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern const CFStringRef kSecTransformActionAttributeValidation API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern Boolean SecTransformRegister(CFStringRef _Nonnull uniqueName, SecTransformCreateFP _Nonnull createTransformFunction, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern SecTransformRef _Nullable SecTransformCreate(CFStringRef _Nonnull name, CFErrorRef _Nullable * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
extern CFTypeRef _Nonnull SecTransformNoData(void) API_DEPRECATED("No longer supported.", macos(10.7, 13.0)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);

#ifdef __cplusplus
}
#endif
#endif

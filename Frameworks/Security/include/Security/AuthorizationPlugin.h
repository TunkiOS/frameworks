#pragma once
#include <os/availability.h>
#include <Security/Authorization.h>

#ifdef __cplusplus
extern "C" {
#endif

struct AuthorizationValue {
    size_t length;
    void * _Nullable data;
};
typedef struct AuthorizationValue AuthorizationValue;

struct AuthorizationValueVector {
    UInt32 count;
    AuthorizationValue * _Nonnull values;
};
typedef struct AuthorizationValueVector AuthorizationValueVector;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AuthorizationContextFlags : UInt32;
typedef enum AuthorizationContextFlags AuthorizationContextFlags;

enum AuthorizationContextFlags : UInt32 {
    kAuthorizationContextFlagExtractable = (1 << 0),
    kAuthorizationContextFlagVolatile = (1 << 1),
    kAuthorizationContextFlagSticky = (1 << 2)
};
#else
typedef UInt32 AuthorizationContextFlags;

enum {
    kAuthorizationContextFlagExtractable = (1 << 0),
    kAuthorizationContextFlagVolatile = (1 << 1),
    kAuthorizationContextFlagSticky = (1 << 2)
};
#endif
typedef const AuthorizationString AuthorizationMechanismId;
typedef const AuthorizationString AuthorizationPluginId;
typedef void *AuthorizationPluginRef;
typedef void *AuthorizationMechanismRef;
struct __OpaqueAuthorizationEngine;
typedef struct __OpaqueAuthorizationEngine *AuthorizationEngineRef;
typedef void *AuthorizationSessionId;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(closed))) AuthorizationResult : UInt32;
typedef enum AuthorizationResult AuthorizationResult;

enum AuthorizationResult : UInt32 {
    kAuthorizationResultAllow,
    kAuthorizationResultDeny,
    kAuthorizationResultUndefined,
    kAuthorizationResultUserCanceled
};
#else
typedef UInt32 AuthorizationResult;

enum {
    kAuthorizationResultAllow,
    kAuthorizationResultDeny,
    kAuthorizationResultUndefined,
    kAuthorizationResultUserCanceled
};
#endif

enum {
    kAuthorizationPluginInterfaceVersion = 0
};

enum {
    kAuthorizationCallbacksVersion = 4
};

struct AuthorizationCallbacks {
    UInt32 version;
    OSStatus (* _Nonnull SetResult)(AuthorizationEngineRef _Nonnull, AuthorizationResult);
    OSStatus (* _Nonnull RequestInterrupt)(AuthorizationEngineRef _Nonnull);
    OSStatus (* _Nonnull DidDeactivate)(AuthorizationEngineRef _Nonnull);
    OSStatus (* _Nonnull GetContextValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull, AuthorizationContextFlags * _Nullable, const AuthorizationValue * _Nullable * _Nullable);
    OSStatus (* _Nonnull SetContextValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull, AuthorizationContextFlags, const AuthorizationValue * _Nonnull);
    OSStatus (* _Nonnull GetHintValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull, const AuthorizationValue * _Nullable * _Nullable);
    OSStatus (* _Nonnull SetHintValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull, const AuthorizationValue * _Nonnull);
    OSStatus (* _Nonnull GetArguments)(AuthorizationEngineRef _Nonnull, const AuthorizationValueVector * _Nullable * _Nonnull);
    OSStatus (* _Nonnull GetSessionId)(AuthorizationEngineRef _Nonnull, AuthorizationSessionId _Nullable * _Nullable);
    OSStatus (* _Nonnull GetImmutableHintValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull, const AuthorizationValue * _Nullable * _Nullable);
    OSStatus (*GetLAContext)(AuthorizationEngineRef _Nonnull, CFTypeRef _Nullable * _Nullable) API_AVAILABLE(macos(10.13));
    OSStatus (*GetTokenIdentities)(AuthorizationEngineRef _Nonnull, CFTypeRef _Nonnull, CFArrayRef _Nullable * _Nullable) API_AVAILABLE(macos(10.13));
    OSStatus (*GetTKTokenWatcher)(AuthorizationEngineRef _Nonnull, CFTypeRef _Nullable * _Nullable) API_AVAILABLE(macos(10.13.4));
    OSStatus (* _Nonnull RemoveHintValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull);
    OSStatus (* _Nonnull RemoveContextValue)(AuthorizationEngineRef _Nonnull, AuthorizationString _Nonnull);
};
typedef struct AuthorizationCallbacks AuthorizationCallbacks;

struct AuthorizationPluginInterface {
    UInt32 version;
    OSStatus (* _Nonnull PluginDestroy)(AuthorizationPluginRef _Nonnull);
    OSStatus (* _Nonnull MechanismCreate)(AuthorizationPluginRef _Nonnull, AuthorizationEngineRef _Nonnull, AuthorizationMechanismId _Nonnull, AuthorizationMechanismRef _Nullable * _Nonnull);
    OSStatus (* _Nonnull MechanismInvoke)(AuthorizationMechanismRef _Nonnull);
    OSStatus (* _Nonnull MechanismDeactivate)(AuthorizationMechanismRef _Nonnull);
    OSStatus (* _Nonnull MechanismDestroy)(AuthorizationMechanismRef _Nonnull);
};
typedef struct AuthorizationPluginInterface AuthorizationPluginInterface;
OSStatus AuthorizationPluginCreate(const AuthorizationCallbacks * _Nonnull callbacks, AuthorizationPluginRef _Nullable * _Nonnull outPlugin, const AuthorizationPluginInterface * _Nullable * _Nonnull outPluginInterface);

#ifdef __cplusplus
}
#endif

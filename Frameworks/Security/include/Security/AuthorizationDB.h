#pragma once
#include <os/availability.h>
#include <Security/Authorization.h>
#include <CoreFoundation/CoreFoundation.h>

#define kAuthorizationRightRule "rule"
#define kAuthorizationRuleIsAdmin "is-admin"
#define kAuthorizationRuleAuthenticateAsSessionUser "authenticate-session-owner"
#define kAuthorizationRuleAuthenticateAsAdmin "authenticate-admin"
#define kAuthorizationRuleClassAllow "allow"
#define kAuthorizationRuleClassDeny "deny"
#define kAuthorizationComment "comment"

#ifdef __cplusplus
extern "C" {
#endif

OSStatus AuthorizationRightGet(const char * _Nonnull rightName, __attribute__((cf_returns_retained)) CFDictionaryRef _Nullable *rightDefinition);
OSStatus AuthorizationRightSet(AuthorizationRef _Nonnull authRef, const char * _Nonnull rightName, CFTypeRef _Nonnull rightDefinition, CFStringRef _Nullable descriptionKey, CFBundleRef _Nullable bundle, CFStringRef _Nullable localeTableName);
OSStatus AuthorizationRightRemove(AuthorizationRef _Nonnull authRef, const char * _Nonnull rightName);

#ifdef __cplusplus
}
#endif

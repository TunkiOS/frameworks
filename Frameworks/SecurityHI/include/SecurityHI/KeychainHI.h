#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

extern OSStatus KCAddAppleSharePassword(AFPServerSignature *serverSignature, StringPtr serverAddress, StringPtr serverName, StringPtr volumeName, StringPtr accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCAddInternetPassword(StringPtr serverName, StringPtr securityDomain, StringPtr accountName, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCAddInternetPasswordWithPath(StringPtr serverName, StringPtr securityDomain, StringPtr accountName, StringPtr path, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCAddGenericPassword(StringPtr serviceName, StringPtr accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCAddItem(KCItemRef item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCUnlock(KCRef keychain, StringPtr password) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCCreateKeychain(StringPtr password, KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus KCChangeSettings(KCRef keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus kcunlock(KCRef keychain, const char *password) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus kccreatekeychain(const char *password, KCRef *keychain) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus kcaddapplesharepassword(AFPServerSignature *serverSignature, const char *serverAddress, const char *serverName, const char *volumeName, const char *accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus kcaddinternetpassword(const char *serverName, const char *securityDomain, const char *accountName, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus kcaddinternetpasswordwithpath(const char *serverName, const char *securityDomain, const char *accountName, const char *path, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern OSStatus kcaddgenericpassword(const char *serviceName, const char *accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif

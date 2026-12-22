// Placeholder bodies for what SecurityHI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SecurityHI/SecurityHI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SecurityHI: %s is not implemented\n", name);
    abort();
}

void DisposeURLNotifyUPP(URLNotifyUPP userUPP) { Stop(__func__); }
void DisposeURLSystemEventUPP(URLSystemEventUPP userUPP) { Stop(__func__); }
OSStatus InvokeURLNotifyUPP(void *userContext, URLEvent event, URLCallbackInfo *callbackInfo, URLNotifyUPP userUPP) { Stop(__func__); }
OSStatus InvokeURLSystemEventUPP(void *userContext, EventRecord *event, URLSystemEventUPP userUPP) { Stop(__func__); }
OSStatus KCAddAppleSharePassword(AFPServerSignature *serverSignature, StringPtr serverAddress, StringPtr serverName, StringPtr volumeName, StringPtr accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus KCAddGenericPassword(StringPtr serviceName, StringPtr accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus KCAddInternetPassword(StringPtr serverName, StringPtr securityDomain, StringPtr accountName, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus KCAddInternetPasswordWithPath(StringPtr serverName, StringPtr securityDomain, StringPtr accountName, StringPtr path, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus KCAddItem(KCItemRef item) { Stop(__func__); }
OSStatus KCChangeSettings(KCRef keychain) { Stop(__func__); }
OSStatus KCCreateKeychain(StringPtr password, KCRef *keychain) { Stop(__func__); }
OSStatus KCUnlock(KCRef keychain, StringPtr password) { Stop(__func__); }
URLNotifyUPP NewURLNotifyUPP(URLNotifyProcPtr userRoutine) { Stop(__func__); }
URLSystemEventUPP NewURLSystemEventUPP(URLSystemEventProcPtr userRoutine) { Stop(__func__); }
OSStatus SecChooseIdentity(CFStringRef displayInfo, CFArrayRef identities, SecIdentityRef *identityRef) { Stop(__func__); }
OSStatus SecChooseIdentityAsSheet(WindowRef parentWindow, EventTargetRef inTarget, CFStringRef displayInfo, CFArrayRef identities) { Stop(__func__); }
OSStatus SecDisplayCertificate(SecCertificateRef certificate, CFArrayRef keychainList) { Stop(__func__); }
OSStatus SecDisplayCertificateGroup(const CSSM_CERTGROUP *certificates, CFArrayRef keychainList) { Stop(__func__); }
OSStatus SecEditTrust(CFStringRef displayInfo, SecTrustRef trust) { Stop(__func__); }
OSStatus SecEditTrustAsSheet(WindowRef parentWindow, EventTargetRef inTarget, CFStringRef displayInfo, SecTrustRef trust) { Stop(__func__); }
OSStatus kcaddapplesharepassword(AFPServerSignature *serverSignature, const char *serverAddress, const char *serverName, const char *volumeName, const char *accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus kcaddgenericpassword(const char *serviceName, const char *accountName, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus kcaddinternetpassword(const char *serverName, const char *securityDomain, const char *accountName, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus kcaddinternetpasswordwithpath(const char *serverName, const char *securityDomain, const char *accountName, const char *path, UInt16 port, OSType protocol, OSType authType, UInt32 passwordLength, const void *passwordData, KCItemRef *item) { Stop(__func__); }
OSStatus kccreatekeychain(const char *password, KCRef *keychain) { Stop(__func__); }
OSStatus kcunlock(KCRef keychain, const char *password) { Stop(__func__); }

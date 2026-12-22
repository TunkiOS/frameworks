#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

typedef SInt32 netfsError API_UNAVAILABLE(ios, tvos, watchos);

#define kNetFSAuthenticationInfoKey CFSTR("AuthenticationInfo")
#define kNetFSServerDisplayNameKey CFSTR("ServerDisplayName")
#define kNetFSSupportsChangePasswordKey CFSTR("SupportsChangePassword")
#define kNetFSSupportsGuestKey CFSTR("SupportsGuest")
#define kNetFSSupportsKerberosKey CFSTR("SupportsKerberos")
#define kNetFSGuestOnlyKey CFSTR("GuestOnly")
#define kNetFSNoMountAuthenticationKey CFSTR("NoMountAuthentication")
#define kNetFSConnectedWithAuthenticationInfoKey CFSTR("ConnectedWithAuthenticationInfo")
#define kNetFSConnectedAsUserKey CFSTR("MountedByUser")
#define kNetFSConnectedAsGuestKey CFSTR("MountedByGuest")
#define kNetFSConnectedMultiUserKey CFSTR("ConnectedMultiUser")
#define kNetFSMechTypesSupportedKey CFSTR("MechTypesSupported")
#define kNAUIOptionKey CFSTR("UIOption")
#define kNAUIOptionNoUI CFSTR("NoUI")
#define kNAUIOptionAllowUI CFSTR("AllowUI")
#define kNAUIOptionForceUI CFSTR("ForceUI")
#define kNetFSSchemeKey CFSTR("Scheme")
#define kNetFSHostKey CFSTR("Host")
#define kNetFSAlternatePortKey CFSTR("AlternatePort")
#define kNetFSAuthorityParamsKey CFSTR("AuthorityParams")
#define kNetFSUserNameKey CFSTR("UserName")
#define kNetFSPasswordKey CFSTR("Password")
#define kNetFSPathKey CFSTR("Path")
#define kNetFSURLOptionsKey CFSTR("URLOptions")
#define kNetFSNoUserPreferencesKey CFSTR("NoUserPreferences")
#define kNetFSForceNewSessionKey CFSTR("ForceNewSession")
#define kNetFSUseAuthenticationInfoKey CFSTR("UseAuthenticationInfo")
#define kNetFSUseGuestKey CFSTR("Guest")
#define kNetFSChangePasswordKey CFSTR("ChangePassword")
#define kNetFSAllowLoopbackKey CFSTR("AllowLoopback")
#define kNetFSUseKerberosKey CFSTR("Kerberos")
#define kNetFSMountedWithAuthenticationInfoKey CFSTR("MountedWithAuthenticationInfo")
#define kNetFSMountedByUserKey CFSTR("MountedByUser")
#define kNetFSMountedByGuestKey CFSTR("MountedByGuest")
#define kNetFSMountedMultiUserKey CFSTR("MountedMultiUser")
#define kNetFSMountedByKerberosKey CFSTR("MountedByKerberos")
#define ENETFSPWDNEEDSCHANGE -5045
#define ENETFSPWDPOLICY -5046
#define ENETFSACCOUNTRESTRICTED -5999
#define ENETFSNOSHARESAVAIL -5998
#define ENETFSNOAUTHMECHSUPP -5997
#define ENETFSNOPROTOVERSSUPP -5996
#define kNetFSGetAccessRightsKey CFSTR("GetAccessRights")
#define kNetFSAlreadyMountedKey CFSTR("AlreadyMounted")
#define kNetFSMountPathKey CFSTR("MountPath")
#define kNetFSHasPasswordKey CFSTR("HasPassword")
#define kNetFSIsHiddenKey CFSTR("IsHidden")
#define kNetFSPrinterShareKey CFSTR("PrinterShare")
#define kNetFSAccessRightsKey CFSTR("AccessRights")
#define kNetFSDisplayNameKey CFSTR("DisplayName")
#define kNetFSPasswordKey CFSTR("Password")
#define kNetFSSoftMountKey CFSTR("SoftMount")
#define kNetFSMountFlagsKey CFSTR("MountFlags")
#define kNetFSAllowSubMountsKey CFSTR("AllowSubMounts")
#define kNetFSMountAtMountDirKey CFSTR("MountAtMountDir")
#define kNetFSOpenURLMountKey CFSTR("OpenURLMount")
#define kNetFSMountedURLKey CFSTR("MountedURL")

typedef void *AsyncRequestID API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern int NetFSMountURLSync(CFURLRef url, CFURLRef mountpath, CFStringRef user, CFStringRef passwd, CFMutableDictionaryRef open_options, CFMutableDictionaryRef mount_options, CFArrayRef *mountpoints) API_AVAILABLE(macos(10.8));
typedef void (^NetFSMountURLBlock)(int, AsyncRequestID, CFArrayRef) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern int NetFSMountURLAsync(CFURLRef url, CFURLRef mountpath, CFStringRef user, CFStringRef passwd, CFMutableDictionaryRef open_options, CFMutableDictionaryRef mount_options, AsyncRequestID *requestID, dispatch_queue_t dispatchq, NetFSMountURLBlock mount_report) API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern int NetFSMountURLCancel(AsyncRequestID requestID) API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern CFStringRef NetFSMountURLProbe(CFStringRef hostname);
__attribute__((visibility("default"))) API_UNAVAILABLE(ios, tvos, watchos) extern CFURLRef NetFSCopyURLForRemountingVolume(CFURLRef localPathURL);

#ifdef __cplusplus
}
#endif

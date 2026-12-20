#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>
#import <Security/Security.h>
#import <CoreWLAN/CoreWLANTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class CWNetwork;

/*
 * Wi-Fi credentials in the keychain. Passwords are kept in the platform's
 * secret store, under a service of this framework's own and an account made
 * from the domain and the network name. A platform without a secret store
 * answers errSecUnimplemented; a missing item answers errSecItemNotFound.
 */

/** Looks up the password saved for a network. */
OSStatus CWKeychainFindWiFiPassword(CWKeychainDomain domain, NSData *ssid, NSString * _Nullable * _Nullable password) CW_AVAILABLE(10_9);

/** Saves the password for a network. */
OSStatus CWKeychainSetWiFiPassword(CWKeychainDomain domain, NSData *ssid, NSString *password) CW_AVAILABLE(10_9);

/** Removes the password saved for a network. */
OSStatus CWKeychainDeleteWiFiPassword(CWKeychainDomain domain, NSData *ssid) CW_AVAILABLE(10_9);

/** Looks up the user name and password saved for an enterprise network. */
OSStatus CWKeychainFindWiFiEAPUsernameAndPassword(CWKeychainDomain domain, NSData *ssid, NSString * _Nullable * _Nullable username, NSString * _Nullable * _Nullable password) CW_AVAILABLE(10_9);

/** Saves the user name and password for an enterprise network. */
OSStatus CWKeychainSetWiFiEAPUsernameAndPassword(CWKeychainDomain domain, NSData *ssid, NSString * _Nullable username, NSString * _Nullable password) CW_AVAILABLE(10_9);

/** Removes the user name and password saved for an enterprise network. */
OSStatus CWKeychainDeleteWiFiEAPUsernameAndPassword(CWKeychainDomain domain, NSData *ssid) CW_AVAILABLE(10_9);

/** Copies the identity saved for an enterprise network. This implementation has no identity store and answers errSecUnimplemented. */
OSStatus CWKeychainCopyWiFiEAPIdentity(CWKeychainDomain domain, NSData *ssid, SecIdentityRef _Nullable * _Nullable identity) CW_AVAILABLE(10_9);

/** Saves the identity for an enterprise network. This implementation answers errSecUnimplemented. */
OSStatus CWKeychainSetWiFiEAPIdentity(CWKeychainDomain domain, NSData *ssid, SecIdentityRef _Nullable identity) CW_AVAILABLE(10_9);

/** Copies the identities usable for 802.1X. This implementation answers errSecUnimplemented. */
OSStatus CWKeychainCopyEAPIdentityList(CFArrayRef _Nullable * _Nullable list) CW_AVAILABLE(10_7);

/** The older name of the lookup of an enterprise user name and password. */
OSStatus CWKeychainCopyEAPUsernameAndPassword(CFDataRef ssidData, CFStringRef _Nullable * _Nullable username, CFStringRef _Nullable * _Nullable password) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainFindWiFiEAPUsernameAndPassword() instead");

/** The older name of the save of an enterprise user name and password. */
OSStatus CWKeychainSetEAPUsernameAndPassword(CFDataRef ssidData, CFStringRef _Nullable username, CFStringRef _Nullable password) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainSetWiFiEAPUsernameAndPassword() instead");

/** The older name of the removal of an enterprise user name and password. */
OSStatus CWKeychainDeleteEAPUsernameAndPassword(CFDataRef ssidData) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainDeleteWiFiEAPUsernameAndPassword() instead");

/** The older name of the identity lookup. */
OSStatus CWKeychainCopyEAPIdentity(CFDataRef ssidData, SecIdentityRef _Nullable * _Nullable identity) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainCopyWiFiEAPIdentity() instead");

/** The older name of the identity save. */
OSStatus CWKeychainSetEAPIdentity(CFDataRef ssidData, SecIdentityRef _Nullable identity) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainSetWiFiEAPIdentity() instead");

/** The older name of the password save. */
OSStatus CWKeychainSetPassword(CFDataRef ssidData, CFStringRef password) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainSetWiFiPassword() instead");

/** The older name of the password lookup. */
OSStatus CWKeychainCopyPassword(CFDataRef ssidData, CFStringRef _Nullable * _Nullable password) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainFindWiFiPassword() instead");

/** The older name of the password removal. */
OSStatus CWKeychainDeletePassword(CFDataRef ssidData) CW_DEPRECATED_MSG(10_7, 10_9, "Use CWKeychainDeleteWiFiPassword() instead");

/** Folds scan results that are the same network seen through several access points into one result each. */
NSSet<CWNetwork *> *CWMergeNetworks(NSSet<CWNetwork *> *networks) CW_AVAILABLE(10_7);

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>

NS_ASSUME_NONNULL_BEGIN

/** The error domain of errors this framework reports. */
FOUNDATION_EXTERN NSString * const CWErrorDomain CW_AVAILABLE(10_7);

/** The first generation's name for the error domain. */
FOUNDATION_EXTERN NSString * const kCWErrorDomain DEPRECATED_MSG_ATTRIBUTE("Use CWErrorDomain.");

#pragma mark - Notifications

/** Posted when an interface is powered on or off. */
FOUNDATION_EXTERN NSString * const CWPowerDidChangeNotification API_DEPRECATED("Monitor CWEventTypePowerDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** Posted when an interface's SSID changes. */
FOUNDATION_EXTERN NSString * const CWSSIDDidChangeNotification API_DEPRECATED("Monitor CWEventTypeSSIDDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** Posted when an interface's BSSID changes. */
FOUNDATION_EXTERN NSString * const CWBSSIDDidChangeNotification API_DEPRECATED("Monitor CWEventTypeBSSIDDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** Posted when an interface's link changes. */
FOUNDATION_EXTERN NSString * const CWLinkDidChangeNotification API_DEPRECATED("Monitor CWEventTypeLinkDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** Posted when an interface's mode changes. */
FOUNDATION_EXTERN NSString * const CWModeDidChangeNotification API_DEPRECATED("Monitor CWEventTypeModeDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** Posted when an interface's country code changes. */
FOUNDATION_EXTERN NSString * const CWCountryCodeDidChangeNotification API_DEPRECATED("Monitor CWEventTypeCountryCodeDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** Posted when an interface's scan cache changes. */
FOUNDATION_EXTERN NSString * const CWScanCacheDidUpdateNotification API_DEPRECATED("Monitor CWEventTypeScanCacheUpdated through CWWiFiClient.", macos(10.7, 10.10));
/** Posted when an interface's link quality changes. */
FOUNDATION_EXTERN NSString * const CWLinkQualityDidChangeNotification API_DEPRECATED("Monitor CWEventTypeLinkQualityDidChange through CWWiFiClient.", macos(10.7, 10.10));
/** Posted when the network service behind an interface changes. */
FOUNDATION_EXTERN NSString * const CWServiceDidChangeNotification API_DEPRECATED("No replacement.", macos(10.7, 10.10));
/** The key in a link quality notification's user info that holds the signal strength. */
FOUNDATION_EXTERN NSString * const CWLinkQualityNotificationRSSIKey API_DEPRECATED("Monitor CWEventTypeLinkQualityDidChange through CWWiFiClient.", macos(10.6, 10.10));
/** The key in a link quality notification's user info that holds the transmit rate. */
FOUNDATION_EXTERN NSString * const CWLinkQualityNotificationTransmitRateKey API_DEPRECATED("Monitor CWEventTypeLinkQualityDidChange through CWWiFiClient.", macos(10.6, 10.10));

#pragma mark - The first generation's notification names

/** The first generation's name for the power change notification. */
FOUNDATION_EXTERN NSString * const kCWPowerDidChangeNotification DEPRECATED_MSG_ATTRIBUTE("Use CWPowerDidChangeNotification.");
/** The first generation's name for the SSID change notification. */
FOUNDATION_EXTERN NSString * const kCWSSIDDidChangeNotification DEPRECATED_MSG_ATTRIBUTE("Use CWSSIDDidChangeNotification.");
/** The first generation's name for the BSSID change notification. */
FOUNDATION_EXTERN NSString * const kCWBSSIDDidChangeNotification DEPRECATED_MSG_ATTRIBUTE("Use CWBSSIDDidChangeNotification.");
/** The first generation's name for the link change notification. */
FOUNDATION_EXTERN NSString * const kCWLinkDidChangeNotification DEPRECATED_MSG_ATTRIBUTE("Use CWLinkDidChangeNotification.");
/** The first generation's name for the mode change notification. */
FOUNDATION_EXTERN NSString * const kCWModeDidChangeNotification DEPRECATED_MSG_ATTRIBUTE("Use CWModeDidChangeNotification.");
/** The first generation's name for the country code change notification. */
FOUNDATION_EXTERN NSString * const kCWCountryCodeDidChangeNotification DEPRECATED_MSG_ATTRIBUTE("Use CWCountryCodeDidChangeNotification.");

#pragma mark - First-generation dictionary keys

/** Scan parameter: the SSID to look for, as a string. */
FOUNDATION_EXTERN NSString * const kCWScanKeySSID DEPRECATED_MSG_ATTRIBUTE("Use -scanForNetworksWithName:error:.");
/** Scan parameter: the BSSID to look for, as a string. */
FOUNDATION_EXTERN NSString * const kCWScanKeyBSSID DEPRECATED_MSG_ATTRIBUTE("Use -scanForNetworksWithName:error:.");
/** Scan parameter: one of the `kCWScanType` values. */
FOUNDATION_EXTERN NSString * const kCWScanKeyScanType DEPRECATED_MSG_ATTRIBUTE("Use -scanForNetworksWithName:error:.");
/** Scan parameter: the pause between channels, in milliseconds. */
FOUNDATION_EXTERN NSString * const kCWScanKeyRestTime DEPRECATED_MSG_ATTRIBUTE("Use -scanForNetworksWithName:error:.");
/** Scan parameter: the time spent on each channel, in milliseconds. */
FOUNDATION_EXTERN NSString * const kCWScanKeyDwellTime DEPRECATED_MSG_ATTRIBUTE("Use -scanForNetworksWithName:error:.");
/** Scan parameter: whether to merge results that share an SSID. */
FOUNDATION_EXTERN NSString * const kCWScanKeyMerge DEPRECATED_MSG_ATTRIBUTE("Use CWMergeNetworks.");

/** Association parameter: the network's passphrase. */
FOUNDATION_EXTERN NSString * const kCWAssocKeyPassphrase DEPRECATED_MSG_ATTRIBUTE("Use -associateToNetwork:password:error:.");
/** Association parameter: a CW8021XProfile for an enterprise network. */
FOUNDATION_EXTERN NSString * const kCWAssocKey8021XProfile DEPRECATED_MSG_ATTRIBUTE("Use -associateToEnterpriseNetwork:identity:username:password:error:.");

/** Ad hoc network parameter: the network name. */
FOUNDATION_EXTERN NSString * const kCWIBSSKeySSID DEPRECATED_MSG_ATTRIBUTE("Use -startIBSSModeWithSSID:security:channel:password:error:.");
/** Ad hoc network parameter: the channel number. */
FOUNDATION_EXTERN NSString * const kCWIBSSKeyChannel DEPRECATED_MSG_ATTRIBUTE("Use -startIBSSModeWithSSID:security:channel:password:error:.");
/** Ad hoc network parameter: the passphrase. */
FOUNDATION_EXTERN NSString * const kCWIBSSKeyPassphrase DEPRECATED_MSG_ATTRIBUTE("Use -startIBSSModeWithSSID:security:channel:password:error:.");

NS_ASSUME_NONNULL_END

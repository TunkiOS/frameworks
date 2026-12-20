#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>

NS_ASSUME_NONNULL_BEGIN

/** Error codes in the `CWErrorDomain` domain. */
typedef NS_ENUM(NSInteger, CWErr) {
    /** The operation succeeded. */
    kCWNoErr = 0,
    /** The 802.1X exchange failed. */
    kCWEAPOLErr = 1,
    /** An argument was not valid. */
    kCWInvalidParameterErr = -3900,
    /** There was not enough memory. */
    kCWNoMemoryErr = -3901,
    /** The failure has no better description. */
    kCWUnknownErr = -3902,
    /** The operation is not supported on this device or platform. */
    kCWNotSupportedErr = -3903,
    /** A value was malformed. */
    kCWInvalidFormatErr = -3904,
    /** The operation took too long. */
    kCWTimeoutErr = -3905,
    /** The access point reported an unspecified failure. */
    kCWUnspecifiedFailureErr = -3906,
    /** The access point does not support the requested capabilities. */
    kCWUnsupportedCapabilitiesErr = -3907,
    /** The access point refused to reassociate. */
    kCWReassociationDeniedErr = -3908,
    /** The access point refused the association. */
    kCWAssociationDeniedErr = -3909,
    /** The authentication algorithm is not supported. */
    kCWAuthenticationAlgorithmUnsupportedErr = -3910,
    /** An authentication frame arrived out of sequence. */
    kCWInvalidAuthenticationSequenceNumberErr = -3911,
    /** The challenge text did not check out. */
    kCWChallengeFailureErr = -3912,
    /** The access point has no room for another station. */
    kCWAPFullErr = -3913,
    /** The supported data rates do not match. */
    kCWUnsupportedRateSetErr = -3914,
    /** Short slot time is not supported. */
    kCWShortSlotUnsupportedErr = -3915,
    /** DSSS-OFDM is not supported. */
    kCWDSSSOFDMUnsupportedErr = -3916,
    /** An information element was not valid. */
    kCWInvalidInformationElementErr = -3917,
    /** The group cipher is not valid. */
    kCWInvalidGroupCipherErr = -3918,
    /** The pairwise cipher is not valid. */
    kCWInvalidPairwiseCipherErr = -3919,
    /** The key management suite is not valid. */
    kCWInvalidAKMPErr = -3920,
    /** The RSN version is not supported. */
    kCWUnsupportedRSNVersionErr = -3921,
    /** The RSN capabilities are not valid. */
    kCWInvalidRSNCapabilitiesErr = -3922,
    /** The cipher suite was rejected. */
    kCWCipherSuiteRejectedErr = -3923,
    /** The pairwise master key is not valid. */
    kCWInvalidPMKErr = -3924,
    /** The supplicant timed out. */
    kCWSupplicantTimeoutErr = -3925,
    /** High-throughput features are not supported. */
    kCWHTFeaturesNotSupportedErr = -3926,
    /** The PCO transition time is not supported. */
    kCWPCOTransitionTimeNotSupportedErr = -3927,
    /** The interface reference is not bound to a device. */
    kCWReferenceNotBoundErr = -3928,
    /** Talking to the system service failed. */
    kCWIPCFailureErr = -3929,
    /** The caller may not perform the operation. */
    kCWOperationNotPermittedErr = -3930,
    /** A general failure. */
    kCWErr = -3931,
} CW_ENUM_AVAILABLE(10_6);

/** The physical layer standard a link or network uses. */
typedef NS_ENUM(NSInteger, CWPHYMode) {
    /** No standard is in use. */
    kCWPHYModeNone = 0,
    /** 802.11a. */
    kCWPHYMode11a = 1,
    /** 802.11b. */
    kCWPHYMode11b = 2,
    /** 802.11g. */
    kCWPHYMode11g = 3,
    /** 802.11n. */
    kCWPHYMode11n = 4,
    /** 802.11ac. */
    kCWPHYMode11ac = 5,
    /** 802.11ax. */
    kCWPHYMode11ax = 6,
    /** 802.11be. */
    kCWPHYMode11be = 7,
} CW_ENUM_AVAILABLE(10_7);

/** How an interface takes part in a network. */
typedef NS_ENUM(NSInteger, CWInterfaceMode) {
    /** The interface is not in a network. */
    kCWInterfaceModeNone = 0,
    /** An ordinary station joined to an access point. */
    kCWInterfaceModeStation = 1,
    /** An ad hoc (IBSS) member. */
    kCWInterfaceModeIBSS = 2,
    /** The interface acts as an access point. */
    kCWInterfaceModeHostAP = 3,
} CW_ENUM_AVAILABLE(10_7);

/** The security a network asks for. */
typedef NS_ENUM(NSInteger, CWSecurity) {
    /** An open network. */
    kCWSecurityNone = 0,
    /** WEP. */
    kCWSecurityWEP = 1,
    /** WPA with a shared passphrase. */
    kCWSecurityWPAPersonal = 2,
    /** WPA and WPA2 with a shared passphrase. */
    kCWSecurityWPAPersonalMixed = 3,
    /** WPA2 with a shared passphrase. */
    kCWSecurityWPA2Personal = 4,
    /** A personal network of a kind not otherwise named. */
    kCWSecurityPersonal = 5,
    /** WEP with 802.1X keys. */
    kCWSecurityDynamicWEP = 6,
    /** WPA with 802.1X. */
    kCWSecurityWPAEnterprise = 7,
    /** WPA and WPA2 with 802.1X. */
    kCWSecurityWPAEnterpriseMixed = 8,
    /** WPA2 with 802.1X. */
    kCWSecurityWPA2Enterprise = 9,
    /** An enterprise network of a kind not otherwise named. */
    kCWSecurityEnterprise = 10,
    /** WPA3 with a shared passphrase. */
    kCWSecurityWPA3Personal = 11,
    /** WPA3 with 802.1X. */
    kCWSecurityWPA3Enterprise = 12,
    /** WPA3 and WPA2 personal together. */
    kCWSecurityWPA3Transition = 13,
    /** Opportunistic wireless encryption. */
    kCWSecurityOWE = 14,
    /** OWE alongside an open network. */
    kCWSecurityOWETransition = 15,
    /** The security could not be determined. */
    kCWSecurityUnknown = NSIntegerMax,
} CW_ENUM_AVAILABLE(10_7);

/** The security of an ad hoc network. */
typedef NS_ENUM(NSInteger, CWIBSSModeSecurity) {
    /** No security. */
    kCWIBSSModeSecurityNone = 0,
    /** 40-bit WEP. */
    kCWIBSSModeSecurityWEP40 = 1,
    /** 104-bit WEP. */
    kCWIBSSModeSecurityWEP104 = 2,
} CW_ENUM_DEPRECATED(10_7, 11_0);

/** The width of a channel. */
typedef NS_ENUM(NSInteger, CWChannelWidth) {
    /** The width is not known. */
    kCWChannelWidthUnknown = 0,
    /** 20 MHz. */
    kCWChannelWidth20MHz = 1,
    /** 40 MHz. */
    kCWChannelWidth40MHz = 2,
    /** 80 MHz. */
    kCWChannelWidth80MHz = 3,
    /** 160 MHz. */
    kCWChannelWidth160MHz = 4,
} CW_ENUM_AVAILABLE(10_7);

/** The frequency band of a channel. */
typedef NS_ENUM(NSInteger, CWChannelBand) {
    /** The band is not known. */
    kCWChannelBandUnknown = 0,
    /** 2.4 GHz. */
    kCWChannelBand2GHz = 1,
    /** 5 GHz. */
    kCWChannelBand5GHz = 2,
    /** 6 GHz. */
    kCWChannelBand6GHz = 3,
} CW_ENUM_AVAILABLE(10_7);

/** Says which traffic a cipher key protects. */
typedef NS_OPTIONS(NSUInteger, CWCipherKeyFlags) {
    /** No flags. */
    kCWCipherKeyFlagsNone = 0,
    /** The key protects unicast traffic. */
    kCWCipherKeyFlagsUnicast = (1UL << 1),
    /** The key protects multicast traffic. */
    kCWCipherKeyFlagsMulticast = (1UL << 2),
    /** The key is used to transmit. */
    kCWCipherKeyFlagsTx = (1UL << 3),
    /** The key is used to receive. */
    kCWCipherKeyFlagsRx = (1UL << 4),
} CW_ENUM_AVAILABLE(10_7);

/** The keychain a stored Wi-Fi credential lives in. */
typedef NS_ENUM(NSInteger, CWKeychainDomain) {
    /** No keychain. */
    kCWKeychainDomainNone = 0,
    /** The user's keychain. */
    kCWKeychainDomainUser = 1,
    /** The system keychain. */
    kCWKeychainDomainSystem = 2,
} CW_ENUM_AVAILABLE(10_10);

/** The kinds of event a client can ask to be told about. */
typedef NS_ENUM(NSInteger, CWEventType) {
    /** No event. */
    CWEventTypeNone = 0,
    /** An interface was powered on or off. */
    CWEventTypePowerDidChange = 1,
    /** An interface joined or left a network, so its SSID changed. */
    CWEventTypeSSIDDidChange = 2,
    /** An interface moved to another access point. */
    CWEventTypeBSSIDDidChange = 3,
    /** The regulatory country changed. */
    CWEventTypeCountryCodeDidChange = 4,
    /** The link came up or went down. */
    CWEventTypeLinkDidChange = 5,
    /** The signal strength or transmit rate changed. */
    CWEventTypeLinkQualityDidChange = 6,
    /** The interface mode changed. */
    CWEventTypeModeDidChange = 7,
    /** The cache of scan results changed. */
    CWEventTypeScanCacheUpdated = 8,
    /** Bluetooth coexistence statistics arrived. */
    CWEventTypeBtCoexStats = 9,
    /** The event is of a kind this version does not know. */
    CWEventTypeUnknown = NSIntegerMax,
} CW_ENUM_AVAILABLE(10_10);

#pragma mark - The first generation's values

/*
 * The first generation of the API (Mac OS X 10.6 and 10.7) described
 * channels, modes and security as NSNumber values drawn from these sets. They
 * remain for programs written against it.
 */

/** Security modes of a first-generation network or profile. */
enum {
    /** An open network. */
    kCWSecurityModeOpen = 0,
    /** WEP. */
    kCWSecurityModeWEP = 1,
    /** WPA with a passphrase. */
    kCWSecurityModeWPA_PSK = 2,
    /** WPA2 with a passphrase. */
    kCWSecurityModeWPA2_PSK = 3,
    /** Dynamic WEP, with 802.1X. */
    kCWSecurityModeDynamicWEP = 4,
    /** WPA with 802.1X. */
    kCWSecurityModeWPA_Enterprise = 5,
    /** WPA2 with 802.1X. */
    kCWSecurityModeWPA2_Enterprise = 6,
    /** Wi-Fi Protected Setup. */
    kCWSecurityModeWPS = 7,
};

/** The type of a first-generation security mode. */
typedef NSInteger CWSecurityMode;

/** Physical layer modes of a first-generation interface or network. */
enum {
    /** 802.11a. */
    kCWPHYMode11A = 0,
    /** 802.11b. */
    kCWPHYMode11B = 1,
    /** 802.11g. */
    kCWPHYMode11G = 2,
    /** 802.11n. */
    kCWPHYMode11N = 3,
};

/** Operating modes of a first-generation interface. */
enum {
    /** An ordinary station. */
    kCWOpModeStation = 0,
    /** An ad hoc member. */
    kCWOpModeIBSS = 1,
    /** An access point. */
    kCWOpModeHostAP = 2,
    /** Passive monitoring. */
    kCWOpModeMonitorMode = 3,
};

/** The type of a first-generation operating mode. */
typedef NSInteger CWOpMode;

/** States of a first-generation interface's connection. */
enum {
    /** Not connected and doing nothing. */
    kCWInterfaceStateInactive = 0,
    /** Looking for networks. */
    kCWInterfaceStateScanning = 1,
    /** Authenticating with an access point. */
    kCWInterfaceStateAuthenticating = 2,
    /** Associating with an access point. */
    kCWInterfaceStateAssociating = 3,
    /** Joined and running. */
    kCWInterfaceStateRunning = 4,
};

/** The type of a first-generation interface state. */
typedef NSInteger CWInterfaceState;

/** How a first-generation scan probes for networks. */
enum {
    /** Send probe requests. */
    kCWScanTypeActive = 0,
    /** Only listen for beacons. */
    kCWScanTypePassive = 1,
    /** Take the quickest look. */
    kCWScanTypeFast = 2,
};

/** The type of a first-generation scan type. */
typedef NSInteger CWScanType;

#pragma mark - The first generation's error names

/** Shorter names the first generation used for the error codes. */
enum {
    kCWParamErr = kCWInvalidParameterErr,
    kCWNoMemErr = kCWNoMemoryErr,
    kCWUknownErr = kCWUnknownErr,
    kCWFormatErr = kCWInvalidFormatErr,
    kCWAuthAlgUnsupportedErr = kCWAuthenticationAlgorithmUnsupportedErr,
    kCWInvalidAuthSeqNumErr = kCWInvalidAuthenticationSequenceNumberErr,
    kCWInvalidInfoElementErr = kCWInvalidInformationElementErr,
    kCWHTFeaturesNotSupported = kCWHTFeaturesNotSupportedErr,
    kCWPCOTransitionTimeNotSupported = kCWPCOTransitionTimeNotSupportedErr,
    kCWRefNotBoundErr = kCWReferenceNotBoundErr,
    kCWIPCError = kCWIPCFailureErr,
    kCWOpNotPermitted = kCWOperationNotPermittedErr,
    kCWError = kCWErr,
};

NS_ASSUME_NONNULL_END

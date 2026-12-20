#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>
#import <Security/Security.h>
#import <CoreWLAN/CoreWLANTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class CWNetwork;
@class CWChannel;
@class CWConfiguration;

/** One Wi-Fi network adapter: its state, the network it is on, and the operations that scan and join. */
CW_CLASS_AVAILABLE(10_6)
@interface CWInterface : NSObject

/** The interface's system name, such as `en0`. */
@property (readonly, nullable) NSString *interfaceName CW_AVAILABLE(10_7);

/** Whether the radio is powered on. */
- (BOOL)powerOn CW_AVAILABLE(10_7);

/** The channels the radio can use. */
- (nullable NSSet<CWChannel *> *)supportedWLANChannels CW_AVAILABLE(10_7);

/** The channel the interface is on. */
- (nullable CWChannel *)wlanChannel CW_AVAILABLE(10_7);

/** The physical layer mode of the current link. */
- (CWPHYMode)activePHYMode CW_AVAILABLE(10_7);

/** The name of the network the interface is on, as text. */
- (nullable NSString *)ssid CW_AVAILABLE(10_6);

/** The name of the network the interface is on, as raw bytes. */
- (nullable NSData *)ssidData CW_AVAILABLE(10_7);

/** The address of the access point the interface is on. */
- (nullable NSString *)bssid CW_AVAILABLE(10_6);

/** The signal strength of the current link, in dBm. */
- (NSInteger)rssiValue CW_AVAILABLE(10_7);

/** The noise level of the current link, in dBm. */
- (NSInteger)noiseMeasurement CW_AVAILABLE(10_7);

/** The security of the current network. */
- (CWSecurity)security CW_AVAILABLE(10_7);

/** The transmit rate of the current link, in Mbit/s. */
- (double)transmitRate CW_AVAILABLE(10_7);

/** The regulatory country code in effect. */
- (nullable NSString *)countryCode CW_AVAILABLE(10_6);

/** How the interface takes part in a network. */
- (CWInterfaceMode)interfaceMode CW_AVAILABLE(10_7);

/** The transmit power, in milliwatts. */
- (NSInteger)transmitPower CW_AVAILABLE(10_7);

/** The interface's hardware address as text. */
- (nullable NSString *)hardwareAddress CW_AVAILABLE(10_7);

/** Whether the network service on the interface is active. */
- (BOOL)serviceActive CW_AVAILABLE(10_7);

/** The results of the most recent scan. */
- (nullable NSSet<CWNetwork *> *)cachedScanResults CW_AVAILABLE(10_7);

/** The interface's configuration. */
- (nullable CWConfiguration *)configuration CW_AVAILABLE(10_6);

/** The names of the Wi-Fi interfaces on this system. */
+ (nullable NSSet<NSString *> *)interfaceNames CW_DEPRECATED_MSG(10_6, 10_10, "Use -[CWWiFiClient interfaceNames] instead");

/** The system's default Wi-Fi interface. */
+ (CWInterface *)interface NS_SWIFT_NAME(interface()) CW_DEPRECATED_MSG(10_6, 10_10, "Use -[CWWiFiClient interface] instead");

/** The interface with the given name. */
+ (CWInterface *)interfaceWithName:(nullable NSString *)name NS_SWIFT_NAME(interface(withName:)) CW_DEPRECATED_MSG(10_6, 10_10, "Use -[CWWiFiClient interfaceWithName:] instead");

/** Creates an interface for the given name, or the default one for nil. */
- (instancetype)initWithInterfaceName:(nullable NSString *)name CW_DEPRECATED_MSG(10_6, 10_10, "Use -[CWWiFiClient interfaceWithName:] instead");

/** Switches the radio on or off. */
- (BOOL)setPower:(BOOL)power error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_6);

/** Tunes the radio to a channel; platforms that cannot report kCWNotSupportedErr. */
- (BOOL)setWLANChannel:(CWChannel *)channel error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_7);

/** Sets the pairwise master key used for the next association. */
- (BOOL)setPairwiseMasterKey:(nullable NSData *)key error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_6);

/** Sets a WEP key. */
- (BOOL)setWEPKey:(nullable NSData *)key flags:(CWCipherKeyFlags)flags index:(NSInteger)index error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_6);

/** Scans for networks, optionally only those with a given name (as raw bytes). */
- (nullable NSSet<CWNetwork *> *)scanForNetworksWithSSID:(nullable NSData *)ssid error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_7);

/** Scans for networks, optionally including hidden ones. */
- (nullable NSSet<CWNetwork *> *)scanForNetworksWithSSID:(nullable NSData *)ssid includeHidden:(BOOL)includeHidden error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_13);

/** Scans for networks, optionally only those with a given name (as text). */
- (nullable NSSet<CWNetwork *> *)scanForNetworksWithName:(nullable NSString *)networkName error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_7);

/** Scans for networks by name, optionally including hidden ones. */
- (nullable NSSet<CWNetwork *> *)scanForNetworksWithName:(nullable NSString *)networkName includeHidden:(BOOL)includeHidden error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_13);

/** Joins a network, with a password if it needs one. */
- (BOOL)associateToNetwork:(CWNetwork *)network password:(nullable NSString *)password error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_7);

/** Leaves the current network. */
- (void)disassociate CW_AVAILABLE(10_6);

/** Joins an enterprise network. */
- (BOOL)associateToEnterpriseNetwork:(CWNetwork *)network identity:(nullable SecIdentityRef)identity username:(nullable NSString *)username password:(nullable NSString *)password error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_7);

/** Starts an ad hoc network. */
- (BOOL)startIBSSModeWithSSID:(NSData *)ssidData security:(CWIBSSModeSecurity)security channel:(NSUInteger)channel password:(nullable NSString *)password error:(out NSError * _Nullable * _Nullable)error CW_DEPRECATED(10_7, 11_0);

/** Applies a configuration. */
- (BOOL)commitConfiguration:(CWConfiguration *)configuration authorization:(nullable id)authorization error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_7);

#pragma mark - First generation

/** The names of the Wi-Fi interfaces on this system, as an array. */
+ (NSArray<NSString *> *)supportedInterfaces DEPRECATED_MSG_ATTRIBUTE("Use -[CWWiFiClient interfaceNames].");

/** Whether another interface is the same adapter. */
- (BOOL)isEqualToInterface:(CWInterface *)interface DEPRECATED_MSG_ATTRIBUTE("Compare -interfaceName.");

/** The interface's system name. */
@property (readonly, nullable) NSString *name DEPRECATED_MSG_ATTRIBUTE("Use -interfaceName.");

/** Whether the radio is powered on. */
@property (readonly) BOOL power DEPRECATED_MSG_ATTRIBUTE("Use -powerOn.");

/** Whether the radio is allowed to save power. */
@property (readonly) BOOL powerSave DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the hardware is present. */
@property (readonly) BOOL deviceAttached DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** The authorization used for changes that need one. */
@property (readwrite, nullable, retain) id authorization DEPRECATED_MSG_ATTRIBUTE("Pass an authorization to -commitConfiguration:authorization:error:.");

/** The interface's channel number, as a number. */
@property (readonly, nullable) NSNumber *channel DEPRECATED_MSG_ATTRIBUTE("Use -wlanChannel.");

/** The transmit power in milliwatts, as a number. */
@property (readonly, nullable) NSNumber *txPower DEPRECATED_MSG_ATTRIBUTE("Use -transmitPower.");

/** The signal strength in dBm, as a number. */
@property (readonly, nullable) NSNumber *rssi DEPRECATED_MSG_ATTRIBUTE("Use -rssiValue.");

/** The noise level in dBm, as a number. */
@property (readonly, nullable) NSNumber *noise DEPRECATED_MSG_ATTRIBUTE("Use -noiseMeasurement.");

/** The transmit rate in Mbit/s, as a number. */
@property (readonly, nullable) NSNumber *txRate DEPRECATED_MSG_ATTRIBUTE("Use -transmitRate.");

/** The physical layer mode as one of the `kCWPHYMode` values. */
@property (readonly, nullable) NSNumber *phyMode DEPRECATED_MSG_ATTRIBUTE("Use -activePHYMode.");

/** The security as one of the `kCWSecurityMode` values. */
@property (readonly, nullable) NSNumber *securityMode DEPRECATED_MSG_ATTRIBUTE("Use -security.");

/** The connection state as one of the `kCWInterfaceState` values. */
@property (readonly, nullable) NSNumber *interfaceState DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** The operating mode as one of the `kCWOpMode` values. */
@property (readonly, nullable) NSNumber *opMode DEPRECATED_MSG_ATTRIBUTE("Use -interfaceMode.");

/** The access point's address as six bytes. */
@property (readonly, nullable) NSData *bssidData DEPRECATED_MSG_ATTRIBUTE("Use -bssid.");

/** The channel numbers the radio supports. */
@property (readonly, nullable) NSArray<NSNumber *> *supportedChannels DEPRECATED_MSG_ATTRIBUTE("Use -supportedWLANChannels.");

/** The physical layer modes the radio supports. */
@property (readonly, nullable) NSArray<NSNumber *> *supportedPHYModes DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio can wake the system on a wireless event. */
@property (readonly) BOOL supportsWoW DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports WEP. */
@property (readonly) BOOL supportsWEP DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports AES-CCM. */
@property (readonly) BOOL supportsAES_CCM DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports ad hoc networks. */
@property (readonly) BOOL supportsIBSS DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports TKIP. */
@property (readonly) BOOL supportsTKIP DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports power management. */
@property (readonly) BOOL supportsPMGT DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio can act as an access point. */
@property (readonly) BOOL supportsHostAP DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports monitor mode. */
@property (readonly) BOOL supportsMonitorMode DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports WPA. */
@property (readonly) BOOL supportsWPA DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports WPA2. */
@property (readonly) BOOL supportsWPA2 DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports WME. */
@property (readonly) BOOL supportsWME DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports the short guard interval at 40 MHz. */
@property (readonly) BOOL supportsShortGI40MHz DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports the short guard interval at 20 MHz. */
@property (readonly) BOOL supportsShortGI20MHz DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether the radio supports a transitional security network. */
@property (readonly) BOOL supportsTSN DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Scans for networks with the given parameters (the `kCWScanKey` keys); returns an array. */
- (nullable NSArray<CWNetwork *> *)scanForNetworksWithParameters:(nullable NSDictionary<NSString *, id> *)parameters error:(out NSError * _Nullable * _Nullable)error DEPRECATED_MSG_ATTRIBUTE("Use -scanForNetworksWithName:error:.");

/** Joins a network with the given parameters (the `kCWAssocKey` keys). */
- (BOOL)associateToNetwork:(CWNetwork *)network parameters:(nullable NSDictionary<NSString *, id> *)parameters error:(out NSError * _Nullable * _Nullable)error DEPRECATED_MSG_ATTRIBUTE("Use -associateToNetwork:password:error:.");

/** Starts an ad hoc network with the given parameters (the `kCWIBSSKey` keys). */
- (BOOL)enableIBSSWithParameters:(nullable NSDictionary<NSString *, id> *)parameters error:(out NSError * _Nullable * _Nullable)error DEPRECATED_MSG_ATTRIBUTE("Use -startIBSSModeWithSSID:security:channel:password:error:.");

/** Tunes the radio to a channel number. */
- (BOOL)setChannel:(NSUInteger)channel error:(out NSError * _Nullable * _Nullable)error DEPRECATED_MSG_ATTRIBUTE("Use -setWLANChannel:error:.");

/** Applies a configuration without an authorization. */
- (BOOL)commitConfiguration:(CWConfiguration *)configuration error:(out NSError * _Nullable * _Nullable)error DEPRECATED_MSG_ATTRIBUTE("Use -commitConfiguration:authorization:error:.");

@end

NS_ASSUME_NONNULL_END

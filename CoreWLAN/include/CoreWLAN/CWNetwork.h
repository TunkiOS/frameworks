#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>
#import <CoreWLAN/CoreWLANTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class CWChannel;
@class CWWirelessProfile;

/** A network found by a scan, as seen through one access point. Instances are immutable. */
CW_CLASS_AVAILABLE(10_6)
@interface CWNetwork : NSObject <NSCopying, NSSecureCoding>

/** The network's name as text, or nil when it is hidden or is not valid text. */
@property (readonly, nullable) NSString *ssid CW_AVAILABLE(10_6);

/** The network's name as raw bytes. */
@property (readonly, nullable) NSData *ssidData CW_AVAILABLE(10_7);

/** The access point's address as text, like `00:11:22:33:44:55`. */
@property (readonly, nullable) NSString *bssid CW_AVAILABLE(10_6);

/** The channel the access point uses. */
@property (nullable, readonly) CWChannel *wlanChannel CW_AVAILABLE(10_7);

/** The received signal strength, in dBm. */
@property (readonly) NSInteger rssiValue CW_AVAILABLE(10_7);

/** The noise level, in dBm; zero when unknown. */
@property (readonly) NSInteger noiseMeasurement CW_AVAILABLE(10_7);

/** The raw information elements of the beacon or probe response. */
@property (readonly, nullable) NSData *informationElementData CW_AVAILABLE(10_7);

/** The regulatory country the access point advertises. */
@property (readonly, nullable) NSString *countryCode CW_AVAILABLE(10_7);

/** The time between beacons, in time units. */
@property (readonly) NSInteger beaconInterval CW_AVAILABLE(10_7);

/** Whether this is an ad hoc network. */
@property (readonly) BOOL ibss CW_AVAILABLE(10_7);

/** Whether another network is the same access point of the same network. */
- (BOOL)isEqualToNetwork:(CWNetwork *)network CW_AVAILABLE(10_6);

/** Whether the network can be joined with the given security. */
- (BOOL)supportsSecurity:(CWSecurity)security CW_AVAILABLE(10_7);

/** Whether the network can be reached with the given physical layer mode. */
- (BOOL)supportsPHYMode:(CWPHYMode)phyMode CW_AVAILABLE(10_8);

#pragma mark - First generation

/** The access point's address as six bytes. */
@property (readonly, nullable) NSData *bssidData DEPRECATED_MSG_ATTRIBUTE("Use -bssid.");

/** The channel number, as a number. */
@property (readonly, nullable) NSNumber *channel DEPRECATED_MSG_ATTRIBUTE("Use -wlanChannel.");

/** The signal strength in dBm, as a number. */
@property (readonly, nullable) NSNumber *rssi DEPRECATED_MSG_ATTRIBUTE("Use -rssiValue.");

/** The noise level in dBm, as a number. */
@property (readonly, nullable) NSNumber *noise DEPRECATED_MSG_ATTRIBUTE("Use -noiseMeasurement.");

/** The security as one of the `kCWSecurityMode` values, as a number. */
@property (readonly, nullable) NSNumber *securityMode DEPRECATED_MSG_ATTRIBUTE("Use -supportsSecurity:.");

/** The physical layer mode as one of the `kCWPHYMode` values, as a number. */
@property (readonly, nullable) NSNumber *phyMode DEPRECATED_MSG_ATTRIBUTE("Use -supportsPHYMode:.");

/** The raw information elements. */
@property (readonly, nullable) NSData *ieData DEPRECATED_MSG_ATTRIBUTE("Use -informationElementData.");

/** Whether this is an ad hoc network. */
@property (readonly) BOOL isIBSS DEPRECATED_MSG_ATTRIBUTE("Use -ibss.");

/** A profile that would join this network, with its SSID and security filled in. */
@property (readonly, nullable) CWWirelessProfile *wirelessProfile DEPRECATED_MSG_ATTRIBUTE("Use CWNetworkProfile.");

@end

NS_ASSUME_NONNULL_END

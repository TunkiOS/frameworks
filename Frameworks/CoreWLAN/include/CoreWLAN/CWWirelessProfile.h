#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class CW8021XProfile;

/** What the first generation of the API used to say how to join a network: its name, security and credentials. */
DEPRECATED_MSG_ATTRIBUTE("Use CWNetworkProfile.")
@interface CWWirelessProfile : NSObject <NSCopying, NSSecureCoding>

/** The network's name. */
@property (copy, nullable) NSString *ssid;

/** The security, as one of the `kCWSecurityMode` values. */
@property (copy, nullable) NSNumber *securityMode;

/** The passphrase, for a personal network. */
@property (copy, nullable) NSString *passphrase;

/** The 802.1X credentials, for an enterprise network. */
@property (copy, nullable) CW8021XProfile *user8021XProfile;

/** A new, empty profile. */
+ (instancetype)profile NS_SWIFT_NAME(profile());

/** Whether another profile has the same contents. */
- (BOOL)isEqualToProfile:(CWWirelessProfile *)profile;

@end

NS_ASSUME_NONNULL_END

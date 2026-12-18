#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>

NS_ASSUME_NONNULL_BEGIN

@class CWNetworkProfile;
@class CWWirelessProfile;

/** The settings of a Wi-Fi interface: the networks it remembers and what needs an administrator. */
CW_CLASS_AVAILABLE(10_6)
@interface CWConfiguration : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/** The remembered networks, in the order they are tried. */
@property (readonly, copy) NSOrderedSet<CWNetworkProfile *> *networkProfiles CW_AVAILABLE(10_7);

/** Whether joining a network needs an administrator. */
@property (readonly) BOOL requireAdministratorForAssociation CW_AVAILABLE(10_7);

/** Whether switching the power needs an administrator. */
@property (readonly) BOOL requireAdministratorForPower CW_AVAILABLE(10_7);

/** Whether creating an ad hoc network needs an administrator. */
@property (readonly) BOOL requireAdministratorForIBSSMode CW_DEPRECATED(10_7, 11_0);

/** Whether networks are remembered once joined. */
@property (readonly) BOOL rememberJoinedNetworks CW_AVAILABLE(10_7);

/** A configuration with default settings. */
+ (instancetype)configuration NS_SWIFT_NAME(configuration()) CW_AVAILABLE(10_6);

/** Creates a configuration with default settings. */
- (instancetype)init CW_AVAILABLE(10_6);

/** Creates a configuration that copies another. */
- (instancetype)initWithConfiguration:(CWConfiguration *)configuration CW_AVAILABLE(10_7);

/** A configuration that copies another. */
+ (instancetype)configurationWithConfiguration:(CWConfiguration *)configuration NS_SWIFT_NAME(configuration(with:)) CW_AVAILABLE(10_7);

/** Whether another configuration has the same settings. */
- (BOOL)isEqualToConfiguration:(CWConfiguration *)configuration CW_AVAILABLE(10_6);

#pragma mark - First generation

/** The networks the system has remembered, as an unordered set of profiles. */
@property (readonly, copy) NSSet<CWWirelessProfile *> *rememberedNetworks DEPRECATED_MSG_ATTRIBUTE("Use -networkProfiles.");

/** The networks to try first, in order. */
@property (readonly, copy) NSArray<CWWirelessProfile *> *preferredNetworks DEPRECATED_MSG_ATTRIBUTE("Use -networkProfiles.");

/** Whether networks are remembered once joined. */
@property (readonly) BOOL alwaysRememberNetworks DEPRECATED_MSG_ATTRIBUTE("Use -rememberJoinedNetworks.");

/** Whether the interface leaves its network when the user logs out. */
@property (readonly) BOOL disconnectOnLogout DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether changing the network needs an administrator. */
@property (readonly) BOOL requireAdminForNetworkChange DEPRECATED_MSG_ATTRIBUTE("Use -requireAdministratorForAssociation.");

/** Whether switching the power needs an administrator. */
@property (readonly) BOOL requireAdminForPowerChange DEPRECATED_MSG_ATTRIBUTE("Use -requireAdministratorForPower.");

/** Whether creating an ad hoc network needs an administrator. */
@property (readonly) BOOL requireAdminForIBSSCreation DEPRECATED_MSG_ATTRIBUTE("Use -requireAdministratorForIBSSMode.");

@end

/** A configuration whose settings can be changed. */
CW_CLASS_AVAILABLE(10_6)
@interface CWMutableConfiguration : CWConfiguration

/** The remembered networks, in the order they are tried. */
@property (copy) NSOrderedSet<CWNetworkProfile *> *networkProfiles CW_AVAILABLE(10_7);

/** Whether joining a network needs an administrator. */
@property BOOL requireAdministratorForAssociation CW_AVAILABLE(10_7);

/** Whether switching the power needs an administrator. */
@property BOOL requireAdministratorForPower CW_AVAILABLE(10_7);

/** Whether creating an ad hoc network needs an administrator. */
@property BOOL requireAdministratorForIBSSMode CW_DEPRECATED(10_7, 11_0);

/** Whether networks are remembered once joined. */
@property BOOL rememberJoinedNetworks CW_AVAILABLE(10_7);

#pragma mark - First generation

/** The networks the system has remembered. */
@property (copy) NSSet<CWWirelessProfile *> *rememberedNetworks DEPRECATED_MSG_ATTRIBUTE("Use -networkProfiles.");

/** The networks to try first, in order. */
@property (copy) NSArray<CWWirelessProfile *> *preferredNetworks DEPRECATED_MSG_ATTRIBUTE("Use -networkProfiles.");

/** Whether networks are remembered once joined. */
@property BOOL alwaysRememberNetworks DEPRECATED_MSG_ATTRIBUTE("Use -rememberJoinedNetworks.");

/** Whether the interface leaves its network when the user logs out. */
@property BOOL disconnectOnLogout DEPRECATED_MSG_ATTRIBUTE("No replacement.");

/** Whether changing the network needs an administrator. */
@property BOOL requireAdminForNetworkChange DEPRECATED_MSG_ATTRIBUTE("Use -requireAdministratorForAssociation.");

/** Whether switching the power needs an administrator. */
@property BOOL requireAdminForPowerChange DEPRECATED_MSG_ATTRIBUTE("Use -requireAdministratorForPower.");

/** Whether creating an ad hoc network needs an administrator. */
@property BOOL requireAdminForIBSSCreation DEPRECATED_MSG_ATTRIBUTE("Use -requireAdministratorForIBSSMode.");

@end

NS_ASSUME_NONNULL_END

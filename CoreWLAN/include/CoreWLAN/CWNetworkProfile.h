#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>
#import <CoreWLAN/CoreWLANTypes.h>

NS_ASSUME_NONNULL_BEGIN

/** A remembered network: the name and security it is joined with. */
CW_CLASS_AVAILABLE(10_7)
@interface CWNetworkProfile : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>

/** The network's name as text. */
@property (readonly, copy, nullable) NSString *ssid CW_AVAILABLE(10_7);

/** The network's name as raw bytes. */
@property (readonly, copy, nullable) NSData *ssidData CW_AVAILABLE(10_7);

/** The security the network uses. */
@property (readonly) CWSecurity security CW_AVAILABLE(10_7);

/** A profile with no name and no security. */
+ (instancetype)networkProfile NS_SWIFT_NAME(networkProfile()) CW_AVAILABLE(10_7);

/** Creates a profile with no name and no security. */
- (instancetype)init CW_AVAILABLE(10_7);

/** Creates a profile that copies another. */
- (instancetype)initWithNetworkProfile:(CWNetworkProfile *)networkProfile CW_AVAILABLE(10_7);

/** A profile that copies another. */
+ (instancetype)networkProfileWithNetworkProfile:(CWNetworkProfile *)networkProfile NS_SWIFT_NAME(networkProfile(with:)) CW_AVAILABLE(10_7);

/** Whether another profile names the same network with the same security. */
- (BOOL)isEqualToNetworkProfile:(CWNetworkProfile *)networkProfile CW_AVAILABLE(10_7);

@end

/** A network profile whose name and security can be changed. */
CW_CLASS_AVAILABLE(10_7)
@interface CWMutableNetworkProfile : CWNetworkProfile

/** The network's name as raw bytes. */
@property (nullable, copy) NSData *ssidData CW_AVAILABLE(10_7);

/** The security the network uses. */
@property CWSecurity security CW_AVAILABLE(10_7);

@end

NS_ASSUME_NONNULL_END

#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>
#import <net/ethernet.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZMACAddress : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithEthernetAddress:(ether_addr_t)ethernetAddress __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithString:(nonnull NSString *)string;
+ (nonnull instancetype)randomLocallyAdministeredAddress;
@property (readonly) ether_addr_t ethernetAddress;
@property (readonly, copy) NSString * _Nonnull string;
@property (readonly, getter=isBroadcastAddress) BOOL isBroadcastAddress;
@property (readonly, getter=isMulticastAddress) BOOL isMulticastAddress;
@property (readonly, getter=isUnicastAddress) BOOL isUnicastAddress;
@property (readonly, getter=isLocallyAdministeredAddress) BOOL isLocallyAdministeredAddress;
@property (readonly, getter=isUniversallyAdministeredAddress) BOOL isUniversallyAdministeredAddress;
@end

#ifdef __cplusplus
}
#endif

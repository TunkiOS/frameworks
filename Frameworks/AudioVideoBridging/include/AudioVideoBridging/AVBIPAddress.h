#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <sys/socket.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos)
@interface AVBIPAddress : NSObject <NSCopying>
- (nonnull instancetype)initWithIPv6Address:(nonnull const uint8_t *)ipv6Address;
- (nonnull instancetype)initWithIPv6AddressData:(nonnull NSData *)ipv6Address;
- (nonnull instancetype)initWithIPv4Address:(uint32_t)ipv4Address;
- (nonnull instancetype)initWithSockAddr:(nonnull const struct sockaddr *)sockAddr;
@property (readonly, assign) BOOL representsIPv4Address;
@property (copy) NSData * _Nonnull ipv6Address;
@property (assign) uint32_t ipv4Address;
@property (copy) NSString *stringRepresentation API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos);
@end

#ifdef __cplusplus
}
#endif

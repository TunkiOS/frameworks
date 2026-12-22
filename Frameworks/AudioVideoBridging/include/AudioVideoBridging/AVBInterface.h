#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>

@class AVBMACAddress;
@class AVB17221EntityDiscovery;
@class AVB17221AECPInterface;
@class AVB17221ACMPInterface;
@protocol AVBInterfaceDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVBInterface : NSObject
@property (readonly, copy) NSString * _Nonnull interfaceName;
@property (readonly, strong, nullable) AVB17221EntityDiscovery *entityDiscovery;
@property (readonly, strong, nullable) AVB17221AECPInterface *aecp;
@property (readonly, strong, nullable) AVB17221ACMPInterface *acmp;
+ (nullable AVBMACAddress *)macAddressForInterfaceNamed:(nonnull NSString *)anInterfaceName;
+ (nullable NSArray<NSString *> *)supportedInterfaces;
+ (BOOL)isAVBEnabledOnInterfaceNamed:(nonnull NSString *)anInterfaceName;
+ (BOOL)isAVBCapableInterfaceNamed:(nonnull NSString *)anInterfaceName;
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithInterfaceName:(nonnull NSString *)anInterfaceName __attribute__((objc_designated_initializer));
+ (uint64_t)myEntityID;
@end

#ifdef __cplusplus
}
#endif

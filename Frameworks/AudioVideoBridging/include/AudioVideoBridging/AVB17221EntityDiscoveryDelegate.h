#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVB17221Entity;
@class AVB17221EntityDiscovery;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVB17221EntityPropertyChanged : NSUInteger;
typedef enum AVB17221EntityPropertyChanged AVB17221EntityPropertyChanged;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221EntityPropertyChanged : NSUInteger {
    AVB17221EntityPropertyChangedTimeToLive = 1,
    AVB17221EntityPropertyChangedGUID API_DEPRECATED("No longer supported.", macos(10.8, 10.9)) = 2,
    AVB17221EntityPropertyChangedEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 2,
    AVB17221EntityPropertyChangedVendorID = 4,
    AVB17221EntityPropertyChangedModelID = 8,
    AVB17221EntityPropertyChangedEntityCapabilities = 16,
    AVB17221EntityPropertyChangedTalkerStreamSources = 32,
    AVB17221EntityPropertyChangedTalkerCapabilities = 64,
    AVB17221EntityPropertyChangedListenerStreamSinks = 128,
    AVB17221EntityPropertyChangedListenerCapabilities = 256,
    AVB17221EntityPropertyChangedControllerCapabilities = 512,
    AVB17221EntityPropertyChangedAvailableIndex = 1024,
    AVB17221EntityPropertyChangedASGrandmasterID API_DEPRECATED("No longer supported.", macos(10.8, 10.9)) = 2048,
    AVB17221EntityPropertyChangedGPTPGrandmasterID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 2048,
    AVB17221EntityPropertyChangedMACAddress = 4096,
    AVB17221EntityPropertyChangedAssociationID = 32768,
    AVB17221EntityPropertyChangedEntityType = 65536,
    AVB17221EntityPropertyChangedIdentifyControlIndex API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 131072,
    AVB17221EntityPropertyChangedInterfaceIndex API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 262144,
    AVB17221EntityPropertyChangedGPTPDomainNumber API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 524288,
    AVB17221EntityPropertyChangedCurrentConfigurationIndex API_AVAILABLE(macos(13)) API_UNAVAILABLE(ios, tvos) = 1048576
};

@protocol AVB17221EntityDiscoveryDelegate
- (void)didAddRemoteEntity:(nonnull AVB17221Entity *)newEntity on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didRemoveRemoteEntity:(nonnull AVB17221Entity *)oldEntity on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didRediscoverRemoteEntity:(nonnull AVB17221Entity *)entity on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didUpdateRemoteEntity:(nonnull AVB17221Entity *)entity changedProperties:(AVB17221EntityPropertyChanged)changedProperties on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didAddLocalEntity:(nonnull AVB17221Entity *)newEntity on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didRemoveLocalEntity:(nonnull AVB17221Entity *)oldEntity on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didRediscoverLocalEntity:(nonnull AVB17221Entity *)entity on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
- (void)didUpdateLocalEntity:(nonnull AVB17221Entity *)entity changedProperties:(AVB17221EntityPropertyChanged)changedProperties on17221EntityDiscovery:(nonnull AVB17221EntityDiscovery *)entityDiscovery;
@end

#ifdef __cplusplus
}
#endif

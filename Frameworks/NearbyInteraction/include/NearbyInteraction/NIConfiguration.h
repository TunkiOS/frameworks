#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIDeviceCapability.h>
#import <NearbyInteraction/NIExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default")))
@interface NIDiscoveryToken : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) id<NIDeviceCapability> _Nonnull deviceCapabilities API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default")))
@interface NIConfiguration : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default")))
@interface NINearbyPeerConfiguration : NIConfiguration
@property (readonly, copy, nonatomic) NIDiscoveryToken * _Nonnull peerDiscoveryToken;
- (nonnull instancetype)initWithPeerToken:(nonnull NIDiscoveryToken *)peerToken;
@property (getter=isCameraAssistanceEnabled, assign, nonatomic) BOOL cameraAssistanceEnabled API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
@property (getter=isExtendedDistanceMeasurementEnabled, assign, nonatomic) BOOL extendedDistanceMeasurementEnabled API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos) __attribute__((visibility("default")))
@interface NINearbyAccessoryConfiguration : NIConfiguration
@property (readonly, copy, nonatomic) NIDiscoveryToken * _Nonnull accessoryDiscoveryToken;
@property (getter=isCameraAssistanceEnabled, assign, nonatomic) BOOL cameraAssistanceEnabled API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error;
- (nullable instancetype)initWithAccessoryData:(nonnull NSData *)accessoryData bluetoothPeerIdentifier:(nonnull NSUUID *)identifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos, macos);
- (nonnull instancetype)initWithBluetoothChannelSoundingIdentifier:(nonnull NSUUID *)bluetoothIdentifier previousBluetoothIdentifier:(nullable NSUUID *)previousBluetoothIdentifier __attribute__((swift_name("init(bluetoothChannelSoundingIdentifier:previousBluetoothIdentifier:)"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

enum __attribute__((enum_extensibility(open))) NIDLTDOADiscoveryMethod : NSInteger;
typedef enum NIDLTDOADiscoveryMethod NIDLTDOADiscoveryMethod API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst);

enum __attribute__((swift_name("NIDLTDOAConfiguration.DiscoveryMethod"))) NIDLTDOADiscoveryMethod : NSInteger {
    NIDLTDOADiscoveryMethodWiFi __attribute__((swift_name("wifi"))) = 0,
    NIDLTDOADiscoveryMethodBluetoothLowEnergy = 1
};

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst) __attribute__((visibility("default")))
@interface NIDLTDOAConfiguration : NIConfiguration
@property (assign, nonatomic) NSInteger networkIdentifier;
@property (assign, nonatomic) NIDLTDOADiscoveryMethod discoveryMethod API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos);
- (nonnull instancetype)initWithNetworkIdentifier:(NSInteger)networkIdentifier;
- (nonnull instancetype)initWithNetworkIdentifier:(NSInteger)networkIdentifier discoveryMethod:(NIDLTDOADiscoveryMethod)discoveryMethod API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

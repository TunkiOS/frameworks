#pragma once
#include <os/availability.h>
#import <DeviceDiscoveryExtension/DDCommon.h>
#import <Foundation/Foundation.h>
#import <Network/Network.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

typedef NSString *DDDeviceProtocolString __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) __attribute__((visibility("default"))) extern const DDDeviceProtocolString _Nonnull DDDeviceProtocolStringInvalid;
API_AVAILABLE(ios(16.0)) __attribute__((visibility("default"))) extern const DDDeviceProtocolString DDDeviceProtocolStringDIAL __attribute__((swift_name("DDDeviceProtocolString.dial")));
enum __attribute__((enum_extensibility(open))) DDDeviceProtocol : NSInteger;
typedef enum DDDeviceProtocol DDDeviceProtocol;

enum __attribute__((swift_name("DDDevice.Protocol"))) DDDeviceProtocol : NSInteger {
    DDDeviceProtocolInvalid __attribute__((swift_name("invalid"))) = 0,
    DDDeviceProtocolDIAL __attribute__((swift_name("dial"))) = 1
};
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0)) extern NSString * _Nonnull DDDeviceProtocolToString(DDDeviceProtocol inValue);
enum __attribute__((enum_extensibility(open))) DDDeviceCategory : NSInteger;
typedef enum DDDeviceCategory DDDeviceCategory;

enum __attribute__((swift_name("DDDevice.Category"))) DDDeviceCategory : NSInteger {
    DDDeviceCategoryHiFiSpeaker __attribute__((swift_name("hifiSpeaker"))) = 0,
    DDDeviceCategoryHiFiSpeakerMultiple __attribute__((swift_name("hifiSpeakerMultiple"))) = 1,
    DDDeviceCategoryTVWithMediaBox __attribute__((swift_name("tvWithMediaBox"))) = 2,
    DDDeviceCategoryTV __attribute__((swift_name("tv"))) = 3,
    DDDeviceCategoryLaptopComputer __attribute__((swift_name("laptopComputer"))) = 4,
    DDDeviceCategoryDesktopComputer __attribute__((swift_name("desktopComputer"))) = 5,
    DDDeviceCategoryAccessorySetup __attribute__((swift_name("accessorySetup"))) = 6
};
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0)) extern NSString * _Nonnull DDDeviceCategoryToString(DDDeviceCategory inValue);
enum __attribute__((enum_extensibility(open))) DDDeviceState : NSInteger;
typedef enum DDDeviceState DDDeviceState;

enum DDDeviceState : NSInteger {
    DDDeviceStateInvalid = 0,
    DDDeviceStateActivating = 10,
    DDDeviceStateActivated = 20,
    DDDeviceStateAuthorized = 25,
    DDDeviceStateInvalidating = 30
};
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0)) extern NSString * _Nonnull DDDeviceStateToString(DDDeviceState inValue);
enum __attribute__((enum_extensibility(open))) DDDeviceMediaPlaybackState : NSInteger;
typedef enum DDDeviceMediaPlaybackState DDDeviceMediaPlaybackState;

enum __attribute__((swift_name("DDDevice.MediaPlaybackState"))) DDDeviceMediaPlaybackState : NSInteger {
    DDDeviceMediaPlaybackStateNoContent = 0,
    DDDeviceMediaPlaybackStatePaused = 1,
    DDDeviceMediaPlaybackStatePlaying = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) DDDeviceSupports : NSUInteger;
typedef enum DDDeviceSupports DDDeviceSupports;

enum DDDeviceSupports : NSUInteger {
    DDDeviceSupportsBluetoothPairingLE = (1U << 1),
    DDDeviceSupportsBluetoothTransportBridging = (1U << 2),
    DDDeviceSupportsBluetoothHID API_AVAILABLE(ios(26.0)) = (1U << 3)
};
enum __attribute__((enum_extensibility(open))) DDDeviceWiFiAwareServiceRole : NSInteger;
typedef enum DDDeviceWiFiAwareServiceRole DDDeviceWiFiAwareServiceRole;

enum __attribute__((swift_name("DDDevice.WiFiAwareServiceRole"))) DDDeviceWiFiAwareServiceRole : NSInteger {
    DDDeviceWiFiAwareServiceRoleSubscriber = 10,
    DDDeviceWiFiAwareServiceRolePublisher = 20
};
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0)) extern NSString * _Nonnull DDDeviceMediaPlaybackStateToString(DDDeviceMediaPlaybackState inValue);

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0))
@interface DDDevice : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDisplayName:(nonnull NSString *)displayName category:(DDDeviceCategory)category protocolType:(nonnull UTType *)protocolType identifier:(nonnull NSString *)identifier __attribute__((objc_designated_initializer));
@property (assign, readwrite, nonatomic) DDDeviceSupports deviceSupports API_AVAILABLE(ios(18.0));
@property (readwrite, nonatomic, strong, nullable) NSUUID *bluetoothIdentifier;
@property (assign, readwrite, nonatomic) DDDeviceCategory category;
@property (readwrite, copy, nonatomic, nullable) NSString *displayImageName API_AVAILABLE(ios(18.0));
@property (readwrite, copy, nonatomic) NSString * _Nonnull displayName;
@property (readwrite, copy, nonatomic) NSString * _Nonnull identifier;
@property (assign, readwrite, nonatomic) DDDeviceMediaPlaybackState mediaPlaybackState API_DEPRECATED("No longer supported.", ios(16.0, 27.0));
@property (readwrite, copy, nonatomic, nullable) NSString *mediaContentTitle API_DEPRECATED("No longer supported.", ios(16.0, 27.0));
@property (readwrite, copy, nonatomic, nullable) NSString *mediaContentSubtitle API_DEPRECATED("No longer supported.", ios(16.0, 27.0));
@property (readwrite, nonatomic, strong, nullable) nw_endpoint_t networkEndpoint __attribute__((swift_private));
@property (assign, readwrite, nonatomic) DDDeviceProtocol protocol;
@property (readwrite, nonatomic, strong) UTType * _Nonnull protocolType;
@property (assign, readwrite, nonatomic) DDDeviceState state;
@property (readwrite, copy, nonatomic, nullable) NSString *SSID API_AVAILABLE(ios(18.0));
@property (assign, readwrite, nonatomic) BOOL supportsGrouping API_AVAILABLE(ios(17.0));
@property (readwrite, copy, nonatomic, nullable) NSData *txtRecordData __attribute__((swift_private));
@property (readwrite, copy, nonatomic) NSURL * _Nonnull url;
@property (readwrite, copy, nonatomic, nullable) NSString *wifiAwareServiceName API_AVAILABLE(ios(26.0));
@property (assign, readwrite, nonatomic) DDDeviceWiFiAwareServiceRole wifiAwareServiceRole API_AVAILABLE(ios(26.0));
@property (readwrite, copy, nonatomic, nullable) NSString *wifiAwareModelName API_AVAILABLE(ios(26.0));
@property (readwrite, copy, nonatomic, nullable) NSString *wifiAwareVendorName API_AVAILABLE(ios(26.0));
@end

#ifdef __cplusplus
}
#endif

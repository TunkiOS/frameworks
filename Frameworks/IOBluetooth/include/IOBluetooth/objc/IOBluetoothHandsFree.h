#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/objc/IOBluetoothDevice.h>
#import <IOBluetooth/objc/IOBluetoothSDPServiceRecord.h>
#import <CoreAudio/AudioHardware.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeDeviceFeatures : uint32_t;
typedef enum IOBluetoothHandsFreeDeviceFeatures IOBluetoothHandsFreeDeviceFeatures;

enum IOBluetoothHandsFreeDeviceFeatures : uint32_t {
    IOBluetoothHandsFreeDeviceFeatureNone = (0),
    IOBluetoothHandsFreeDeviceFeatureECAndOrNRFunction = (1 << 0),
    IOBluetoothHandsFreeDeviceFeatureThreeWayCalling = (1 << 1),
    IOBluetoothHandsFreeDeviceFeatureCLIPresentation = (1 << 2),
    IOBluetoothHandsFreeDeviceFeatureVoiceRecognition = (1 << 3),
    IOBluetoothHandsFreeDeviceFeatureRemoteVolumeControl = (1 << 4),
    IOBluetoothHandsFreeDeviceFeatureEnhancedCallStatus = (1 << 5),
    IOBluetoothHandsFreeDeviceFeatureEnhancedCallControl = (1 << 6),
    IOBluetoothHandsFreeDeviceFeatureCodecNegotiation = (1 << 7)
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeAudioGatewayFeatures : uint32_t;
typedef enum IOBluetoothHandsFreeAudioGatewayFeatures IOBluetoothHandsFreeAudioGatewayFeatures;

enum IOBluetoothHandsFreeAudioGatewayFeatures : uint32_t {
    IOBluetoothHandsFreeAudioGatewayFeatureNone = (0),
    IOBluetoothHandsFreeAudioGatewayFeatureThreeWayCalling = (1 << 0),
    IOBluetoothHandsFreeAudioGatewayFeatureECAndOrNRFunction = (1 << 1),
    IOBluetoothHandsFreeAudioGatewayFeatureVoiceRecognition = (1 << 2),
    IOBluetoothHandsFreeAudioGatewayFeatureInBandRingTone = (1 << 3),
    IOBluetoothHandsFreeAudioGatewayFeatureAttachedNumberToVoiceTag = (1 << 4),
    IOBluetoothHandsFreeAudioGatewayFeatureRejectCallCapability = (1 << 5),
    IOBluetoothHandsFreeAudioGatewayFeatureEnhancedCallStatus = (1 << 6),
    IOBluetoothHandsFreeAudioGatewayFeatureEnhancedCallControl = (1 << 7),
    IOBluetoothHandsFreeAudioGatewayFeatureExtendedErrorResultCodes = (1 << 8),
    IOBluetoothHandsFreeAudioGatewayFeatureCodecNegotiation = (1 << 9)
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeCallHoldModes : NSUInteger;
typedef enum IOBluetoothHandsFreeCallHoldModes IOBluetoothHandsFreeCallHoldModes;

enum IOBluetoothHandsFreeCallHoldModes : NSUInteger {
    IOBluetoothHandsFreeCallHoldMode0 = 1 << 0,
    IOBluetoothHandsFreeCallHoldMode1 = 1 << 1,
    IOBluetoothHandsFreeCallHoldMode1idx = 1 << 2,
    IOBluetoothHandsFreeCallHoldMode2 = 1 << 3,
    IOBluetoothHandsFreeCallHoldMode2idx = 1 << 4,
    IOBluetoothHandsFreeCallHoldMode3 = 1 << 5,
    IOBluetoothHandsFreeCallHoldMode4 = 1 << 6
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeCodecID : uint8_t;
typedef enum IOBluetoothHandsFreeCodecID IOBluetoothHandsFreeCodecID;

enum IOBluetoothHandsFreeCodecID : uint8_t {
    IOBluetoothHandsFreeCodecIDCVSD = 1,
    IOBluetoothHandsFreeCodecIDmSBC = 2,
    IOBluetoothHandsFreeCodecIDAACELD = 128
};
extern NSString *const IOBluetoothHandsFreeIndicatorService;
extern NSString *const IOBluetoothHandsFreeIndicatorCall;
extern NSString *const IOBluetoothHandsFreeIndicatorCallSetup;
extern NSString *const IOBluetoothHandsFreeIndicatorCallHeld;
extern NSString *const IOBluetoothHandsFreeIndicatorSignal;
extern NSString *const IOBluetoothHandsFreeIndicatorRoam;
extern NSString *const IOBluetoothHandsFreeIndicatorBattChg;
extern NSString *const IOBluetoothHandsFreeCallIndex;
extern NSString *const IOBluetoothHandsFreeCallDirection;
extern NSString *const IOBluetoothHandsFreeCallStatus;
extern NSString *const IOBluetoothHandsFreeCallMode;
extern NSString *const IOBluetoothHandsFreeCallMultiparty;
extern NSString *const IOBluetoothHandsFreeCallNumber;
extern NSString *const IOBluetoothHandsFreeCallType;
extern NSString *const IOBluetoothHandsFreeCallName;
enum __attribute__((enum_extensibility(open))) IOBluetoothSMSMode : NSUInteger;
typedef enum IOBluetoothSMSMode IOBluetoothSMSMode;

enum IOBluetoothSMSMode : NSUInteger {
    IOBluetoothSMSModePDU,
    IOBluetoothSMSModeText
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeSMSSupport : NSUInteger;
typedef enum IOBluetoothHandsFreeSMSSupport IOBluetoothHandsFreeSMSSupport;

enum IOBluetoothHandsFreeSMSSupport : NSUInteger {
    IOBluetoothHandsFreePhase2SMSSupport = 1 << 0,
    IOBluetoothHandsFreePhase2pSMSSupport = 1 << 1,
    IOBluetoothHandsFreeManufactureSpecificSMSSupport = 1 << 2
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreePDUMessageStatus : NSUInteger;
typedef enum IOBluetoothHandsFreePDUMessageStatus IOBluetoothHandsFreePDUMessageStatus;

enum IOBluetoothHandsFreePDUMessageStatus : NSUInteger {
    IOBluetoothHandsFreePDUStatusRecUnread = 0,
    IOBluetoothHandsFreePDUStatusRecRead = 1,
    IOBluetoothHandsFreePDUStatusStoUnsent = 2,
    IOBluetoothHandsFreePDUStatusStoSent = 3,
    IOBluetoothHandsFreePDUStatusAll = 4
};
extern NSString *const IOBluetoothPDUServicCenterAddress;
extern NSString *const IOBluetoothPDUServiceCenterAddressType;
extern NSString *const IOBluetoothPDUType;
extern NSString *const IOBluetoothPDUOriginatingAddress;
extern NSString *const IOBluetoothPDUOriginatingAddressType;
extern NSString *const IOBluetoothPDUProtocolID;
extern NSString *const IOBluetoothPDUTimestamp;
extern NSString *const IOBluetoothPDUEncoding;
extern NSString *const IOBluetoothPDUUserData;
@class IOBluetoothRFCOMMChannel;
@class IOBluetoothHandsFreeExpansion;
@protocol IOBluetoothHandsFreeDelegate;

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothHandsFree : NSObject {
@protected
    IOBluetoothRFCOMMChannel *_rfcommChannel;
    IOBluetoothUserNotification *_rfcommChannelNotification;
    uint32_t _supportedFeatures;
    void *_reserved1;
    float _previousInputVolume;
    float _previousOutputVolume;
    BOOL _previousOutputMuted;
    IOBluetoothDevice *_device;
    BluetoothRFCOMMChannelID _deviceRFCOMMChannelID;
    uint32_t _deviceSupportedFeatures;
    uint32_t _deviceCallHoldModes;
    uint32_t _deviceSupportedSMSServices;
    NSMutableArray *_statusIndicators;
    int _handsFreeState;
    IOBluetoothSMSMode _SMSMode;
    BOOL _SMSEnabled;
    BOOL _connectSCOAfterSLCConnected;
    IOBluetoothHandsFreeExpansion *_reserved;
}
@property (assign) uint32_t supportedFeatures API_AVAILABLE(macos(10.7));
@property (assign) float inputVolume API_AVAILABLE(macos(10.7));
@property (getter=isInputMuted, assign) BOOL inputMuted API_AVAILABLE(macos(10.7));
@property (assign) float outputVolume API_AVAILABLE(macos(10.7));
@property (getter=isOutputMuted, assign) BOOL outputMuted API_AVAILABLE(macos(10.7));
@property (readonly, retain) IOBluetoothDevice *device API_AVAILABLE(macos(10.7));
@property (readonly) uint32_t deviceSupportedFeatures API_AVAILABLE(macos(10.7));
@property (readonly) uint32_t deviceSupportedSMSServices API_AVAILABLE(macos(10.7));
@property (readonly) uint32_t deviceCallHoldModes API_AVAILABLE(macos(10.7));
@property (readonly) IOBluetoothSMSMode SMSMode API_AVAILABLE(macos(10.7));
@property (readonly, getter=isSMSEnabled) BOOL SMSEnabled API_AVAILABLE(macos(10.7));
@property (assign) id<IOBluetoothHandsFreeDelegate> delegate API_AVAILABLE(macos(10.7));
- (int)indicator:(NSString *)indicatorName API_AVAILABLE(macos(10.7));
- (void)setIndicator:(NSString *)indicatorName value:(int)indicatorValue API_AVAILABLE(macos(10.7));
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id<IOBluetoothHandsFreeDelegate>)inDelegate API_AVAILABLE(macos(10.7));
- (void)connect API_AVAILABLE(macos(10.7));
- (void)disconnect API_AVAILABLE(macos(10.7));
@property (readonly, getter=isConnected) BOOL connected API_AVAILABLE(macos(10.7));
- (void)connectSCO API_AVAILABLE(macos(10.7));
- (void)disconnectSCO API_AVAILABLE(macos(10.7));
- (BOOL)isSCOConnected API_AVAILABLE(macos(10.7));
@end

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothHandsFreeDelegate <NSObject>
@optional
- (void)handsFree:(IOBluetoothHandsFree *)device connected:(NSNumber *)status API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFree *)device disconnected:(NSNumber *)status API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFree *)device scoConnectionOpened:(NSNumber *)status API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFree *)device scoConnectionClosed:(NSNumber *)status API_AVAILABLE(macos(10.7));
@end

API_UNAVAILABLE(ios, tvos, watchos)
@interface IOBluetoothDevice(HandsFreeDeviceAdditions)
- (NSString *)handsFreeAudioGatewayDriverID API_DEPRECATED("No longer supported.", macos(10.7, 10.8));
- (IOBluetoothSDPServiceRecord *)handsFreeAudioGatewayServiceRecord API_AVAILABLE(macos(10.7));
@property (readonly, getter=isHandsFreeAudioGateway) BOOL handsFreeAudioGateway API_AVAILABLE(macos(10.7));
- (NSString *)handsFreeDeviceDriverID API_DEPRECATED("No longer supported.", macos(10.7, 10.8));
- (IOBluetoothSDPServiceRecord *)handsFreeDeviceServiceRecord API_AVAILABLE(macos(10.7));
@property (readonly, getter=isHandsFreeDevice) BOOL handsFreeDevice API_AVAILABLE(macos(10.7));
@end

API_UNAVAILABLE(ios, tvos, watchos)
@interface IOBluetoothSDPServiceRecord(HandsFreeSDPServiceRecordAdditions)
- (uint16_t)handsFreeSupportedFeatures API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif

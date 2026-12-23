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

/// What a hands-free device can do.
enum IOBluetoothHandsFreeDeviceFeatures : uint32_t {
    /// The hands-free device can do none.
    IOBluetoothHandsFreeDeviceFeatureNone = (0),
    /// The hands-free device can do EC and or NR function.
    IOBluetoothHandsFreeDeviceFeatureECAndOrNRFunction = (1 << 0),
    /// The hands-free device can do three way calling.
    IOBluetoothHandsFreeDeviceFeatureThreeWayCalling = (1 << 1),
    /// The hands-free device can do CLI presentation.
    IOBluetoothHandsFreeDeviceFeatureCLIPresentation = (1 << 2),
    /// The hands-free device can do voice recognition.
    IOBluetoothHandsFreeDeviceFeatureVoiceRecognition = (1 << 3),
    /// The hands-free device can do remote volume control.
    IOBluetoothHandsFreeDeviceFeatureRemoteVolumeControl = (1 << 4),
    /// The hands-free device can do enhanced call status.
    IOBluetoothHandsFreeDeviceFeatureEnhancedCallStatus = (1 << 5),
    /// The hands-free device can do enhanced call control.
    IOBluetoothHandsFreeDeviceFeatureEnhancedCallControl = (1 << 6),
    /// The hands-free device can do codec negotiation.
    IOBluetoothHandsFreeDeviceFeatureCodecNegotiation = (1 << 7)
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeAudioGatewayFeatures : uint32_t;
typedef enum IOBluetoothHandsFreeAudioGatewayFeatures IOBluetoothHandsFreeAudioGatewayFeatures;

/// What a phone can do.
enum IOBluetoothHandsFreeAudioGatewayFeatures : uint32_t {
    /// The phone can do none.
    IOBluetoothHandsFreeAudioGatewayFeatureNone = (0),
    /// The phone can do three way calling.
    IOBluetoothHandsFreeAudioGatewayFeatureThreeWayCalling = (1 << 0),
    /// The phone can do EC and or NR function.
    IOBluetoothHandsFreeAudioGatewayFeatureECAndOrNRFunction = (1 << 1),
    /// The phone can do voice recognition.
    IOBluetoothHandsFreeAudioGatewayFeatureVoiceRecognition = (1 << 2),
    /// The phone can do in band ring tone.
    IOBluetoothHandsFreeAudioGatewayFeatureInBandRingTone = (1 << 3),
    /// The phone can do attached number to voice tag.
    IOBluetoothHandsFreeAudioGatewayFeatureAttachedNumberToVoiceTag = (1 << 4),
    /// The phone can do reject call capability.
    IOBluetoothHandsFreeAudioGatewayFeatureRejectCallCapability = (1 << 5),
    /// The phone can do enhanced call status.
    IOBluetoothHandsFreeAudioGatewayFeatureEnhancedCallStatus = (1 << 6),
    /// The phone can do enhanced call control.
    IOBluetoothHandsFreeAudioGatewayFeatureEnhancedCallControl = (1 << 7),
    /// The phone can do extended error result codes.
    IOBluetoothHandsFreeAudioGatewayFeatureExtendedErrorResultCodes = (1 << 8),
    /// The phone can do codec negotiation.
    IOBluetoothHandsFreeAudioGatewayFeatureCodecNegotiation = (1 << 9)
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeCallHoldModes : NSUInteger;
typedef enum IOBluetoothHandsFreeCallHoldModes IOBluetoothHandsFreeCallHoldModes;

/// What can be done with several calls.
enum IOBluetoothHandsFreeCallHoldModes : NSUInteger {
    /// Ends all calls that are held.
    IOBluetoothHandsFreeCallHoldMode0 = 1 << 0,
    /// Ends the active calls and takes the other.
    IOBluetoothHandsFreeCallHoldMode1 = 1 << 1,
    /// Ends one call.
    IOBluetoothHandsFreeCallHoldMode1idx = 1 << 2,
    /// Holds the active calls and takes the other.
    IOBluetoothHandsFreeCallHoldMode2 = 1 << 3,
    /// Holds all calls but one.
    IOBluetoothHandsFreeCallHoldMode2idx = 1 << 4,
    /// Adds the held call to the active one.
    IOBluetoothHandsFreeCallHoldMode3 = 1 << 5,
    /// Connects the two others and leaves.
    IOBluetoothHandsFreeCallHoldMode4 = 1 << 6
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeCodecID : uint8_t;
typedef enum IOBluetoothHandsFreeCodecID IOBluetoothHandsFreeCodecID;

/// How the sound is coded.
enum IOBluetoothHandsFreeCodecID : uint8_t {
    /// The codec CVSD.
    IOBluetoothHandsFreeCodecIDCVSD = 1,
    /// The codec mSBC.
    IOBluetoothHandsFreeCodecIDmSBC = 2,
    /// The codec AACELD.
    IOBluetoothHandsFreeCodecIDAACELD = 128
};
/// The name of the indicator for service.
extern NSString *const IOBluetoothHandsFreeIndicatorService;
/// The name of the indicator for call.
extern NSString *const IOBluetoothHandsFreeIndicatorCall;
/// The name of the indicator for call setup.
extern NSString *const IOBluetoothHandsFreeIndicatorCallSetup;
/// The name of the indicator for call held.
extern NSString *const IOBluetoothHandsFreeIndicatorCallHeld;
/// The name of the indicator for signal.
extern NSString *const IOBluetoothHandsFreeIndicatorSignal;
/// The name of the indicator for roam.
extern NSString *const IOBluetoothHandsFreeIndicatorRoam;
/// The name of the indicator for batt chg.
extern NSString *const IOBluetoothHandsFreeIndicatorBattChg;
/// The key for a call's index.
extern NSString *const IOBluetoothHandsFreeCallIndex;
/// The key for a call's direction.
extern NSString *const IOBluetoothHandsFreeCallDirection;
/// The key for a call's status.
extern NSString *const IOBluetoothHandsFreeCallStatus;
/// The key for a call's mode.
extern NSString *const IOBluetoothHandsFreeCallMode;
/// The key for a call's multiparty.
extern NSString *const IOBluetoothHandsFreeCallMultiparty;
/// The key for a call's number.
extern NSString *const IOBluetoothHandsFreeCallNumber;
/// The key for a call's type.
extern NSString *const IOBluetoothHandsFreeCallType;
/// The key for a call's name.
extern NSString *const IOBluetoothHandsFreeCallName;
enum __attribute__((enum_extensibility(open))) IOBluetoothSMSMode : NSUInteger;
typedef enum IOBluetoothSMSMode IOBluetoothSMSMode;

/// How messages come.
enum IOBluetoothSMSMode : NSUInteger {
    /// Messages come as PDU.
    IOBluetoothSMSModePDU,
    /// Messages come as Text.
    IOBluetoothSMSModeText
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreeSMSSupport : NSUInteger;
typedef enum IOBluetoothHandsFreeSMSSupport IOBluetoothHandsFreeSMSSupport;

/// Which messages a phone knows.
enum IOBluetoothHandsFreeSMSSupport : NSUInteger {
    /// The phone knows messages of phase2.
    IOBluetoothHandsFreePhase2SMSSupport = 1 << 0,
    /// The phone knows messages of phase2p.
    IOBluetoothHandsFreePhase2pSMSSupport = 1 << 1,
    /// The phone knows messages of manufacture specific.
    IOBluetoothHandsFreeManufactureSpecificSMSSupport = 1 << 2
};
enum __attribute__((enum_extensibility(open))) IOBluetoothHandsFreePDUMessageStatus : NSUInteger;
typedef enum IOBluetoothHandsFreePDUMessageStatus IOBluetoothHandsFreePDUMessageStatus;

/// Which messages are meant.
enum IOBluetoothHandsFreePDUMessageStatus : NSUInteger {
    /// Which messages are meant: rec unread.
    IOBluetoothHandsFreePDUStatusRecUnread = 0,
    /// Which messages are meant: rec read.
    IOBluetoothHandsFreePDUStatusRecRead = 1,
    /// Which messages are meant: sto unsent.
    IOBluetoothHandsFreePDUStatusStoUnsent = 2,
    /// Which messages are meant: sto sent.
    IOBluetoothHandsFreePDUStatusStoSent = 3,
    /// Which messages are meant: all.
    IOBluetoothHandsFreePDUStatusAll = 4
};
/// The key for a message's servic center address.
extern NSString *const IOBluetoothPDUServicCenterAddress;
/// The key for a message's service center address type.
extern NSString *const IOBluetoothPDUServiceCenterAddressType;
/// The key for a message's type.
extern NSString *const IOBluetoothPDUType;
/// The key for a message's originating address.
extern NSString *const IOBluetoothPDUOriginatingAddress;
/// The key for a message's originating address type.
extern NSString *const IOBluetoothPDUOriginatingAddressType;
/// The key for a message's protocol ID.
extern NSString *const IOBluetoothPDUProtocolID;
/// The key for a message's timestamp.
extern NSString *const IOBluetoothPDUTimestamp;
/// The key for a message's encoding.
extern NSString *const IOBluetoothPDUEncoding;
/// The key for a message's user data.
extern NSString *const IOBluetoothPDUUserData;
@class IOBluetoothRFCOMMChannel;
@class IOBluetoothHandsFreeExpansion;
@protocol IOBluetoothHandsFreeDelegate;

/// What a phone and a hands-free device have in common.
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
/// What this side can do.
@property (assign) uint32_t supportedFeatures API_AVAILABLE(macos(10.7));
/// How loud the microphone is.
@property (assign) float inputVolume API_AVAILABLE(macos(10.7));
/// Whether the microphone is off.
@property (getter=isInputMuted, assign) BOOL inputMuted API_AVAILABLE(macos(10.7));
/// How loud the speaker is.
@property (assign) float outputVolume API_AVAILABLE(macos(10.7));
/// Whether the speaker is off.
@property (getter=isOutputMuted, assign) BOOL outputMuted API_AVAILABLE(macos(10.7));
/// The device.
@property (readonly, retain) IOBluetoothDevice *device API_AVAILABLE(macos(10.7));
/// What the other side can do.
@property (readonly) uint32_t deviceSupportedFeatures API_AVAILABLE(macos(10.7));
/// Which messages the other side knows.
@property (readonly) uint32_t deviceSupportedSMSServices API_AVAILABLE(macos(10.7));
/// How the other side can hold calls.
@property (readonly) uint32_t deviceCallHoldModes API_AVAILABLE(macos(10.7));
/// How messages come.
@property (readonly) IOBluetoothSMSMode SMSMode API_AVAILABLE(macos(10.7));
/// Whether messages come.
@property (readonly, getter=isSMSEnabled) BOOL SMSEnabled API_AVAILABLE(macos(10.7));
/// Is told of everything.
@property (assign) id<IOBluetoothHandsFreeDelegate> delegate API_AVAILABLE(macos(10.7));
/// The value of an indicator.
- (int)indicator:(NSString *)indicatorName API_AVAILABLE(macos(10.7));
/// Sets an indicator.
- (void)setIndicator:(NSString *)indicatorName value:(int)indicatorValue API_AVAILABLE(macos(10.7));
/// Makes one for a device.
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id<IOBluetoothHandsFreeDelegate>)inDelegate API_AVAILABLE(macos(10.7));
/// Connects.
- (void)connect API_AVAILABLE(macos(10.7));
/// Leaves.
- (void)disconnect API_AVAILABLE(macos(10.7));
/// Whether it is connected.
@property (readonly, getter=isConnected) BOOL connected API_AVAILABLE(macos(10.7));
/// Connects audio.
- (void)connectSCO API_AVAILABLE(macos(10.7));
/// Ends audio.
- (void)disconnectSCO API_AVAILABLE(macos(10.7));
/// Whether audio is connected.
- (BOOL)isSCOConnected API_AVAILABLE(macos(10.7));
@end

/// Is told how the connection is.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothHandsFreeDelegate <NSObject>
@optional
/// It is connected, or that failed.
- (void)handsFree:(IOBluetoothHandsFree *)device connected:(NSNumber *)status API_AVAILABLE(macos(10.7));
/// It has ended.
- (void)handsFree:(IOBluetoothHandsFree *)device disconnected:(NSNumber *)status API_AVAILABLE(macos(10.7));
/// Audio is connected, or that failed.
- (void)handsFree:(IOBluetoothHandsFree *)device scoConnectionOpened:(NSNumber *)status API_AVAILABLE(macos(10.7));
/// Audio has ended.
- (void)handsFree:(IOBluetoothHandsFree *)device scoConnectionClosed:(NSNumber *)status API_AVAILABLE(macos(10.7));
@end

/// Hands-free services of a device.
API_UNAVAILABLE(ios, tvos, watchos)
@interface IOBluetoothDevice(HandsFreeDeviceAdditions)
/// The name of its driver as a phone.
- (NSString *)handsFreeAudioGatewayDriverID API_DEPRECATED("No longer supported.", macos(10.7, 10.8));
/// Its service as a phone.
- (IOBluetoothSDPServiceRecord *)handsFreeAudioGatewayServiceRecord API_AVAILABLE(macos(10.7));
/// Whether it is a phone.
@property (readonly, getter=isHandsFreeAudioGateway) BOOL handsFreeAudioGateway API_AVAILABLE(macos(10.7));
/// The name of its driver as a hands-free device.
- (NSString *)handsFreeDeviceDriverID API_DEPRECATED("No longer supported.", macos(10.7, 10.8));
/// Its service as a hands-free device.
- (IOBluetoothSDPServiceRecord *)handsFreeDeviceServiceRecord API_AVAILABLE(macos(10.7));
/// Whether it is a hands-free device.
@property (readonly, getter=isHandsFreeDevice) BOOL handsFreeDevice API_AVAILABLE(macos(10.7));
@end

/// Hands-free services.
API_UNAVAILABLE(ios, tvos, watchos)
@interface IOBluetoothSDPServiceRecord(HandsFreeSDPServiceRecordAdditions)
/// What the service can do.
- (uint16_t)handsFreeSupportedFeatures API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif

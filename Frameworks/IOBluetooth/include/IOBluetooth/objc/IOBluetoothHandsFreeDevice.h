#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/objc/IOBluetoothDevice.h>
#import <IOBluetooth/objc/IOBluetoothHandsFree.h>

@class IOBluetoothDevice;
@class IOBluetoothHandsFreeDeviceExpansion;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothHandsFreeDevice : IOBluetoothHandsFree {
@protected
    BOOL _rejectSCOConnection;
    int _ringAttempt;
    BOOL _outstandingCommand;
    IOBluetoothHandsFreeDeviceExpansion *_expansion;
    NSMutableArray *_commandQueue;
}
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id)delegate API_AVAILABLE(macos(10.7));
- (void)dialNumber:(NSString *)aNumber API_AVAILABLE(macos(10.7));
- (void)memoryDial:(int)memoryLocation API_AVAILABLE(macos(10.7));
- (void)redial API_AVAILABLE(macos(10.7));
- (void)endCall API_AVAILABLE(macos(10.7));
- (void)acceptCall API_AVAILABLE(macos(10.7));
- (void)acceptCallOnPhone API_AVAILABLE(macos(10.7));
- (void)sendDTMF:(NSString *)character API_AVAILABLE(macos(10.7));
- (void)subscriberNumber API_AVAILABLE(macos(10.7));
- (void)currentCallList API_AVAILABLE(macos(10.7));
- (void)releaseHeldCalls API_AVAILABLE(macos(10.7));
- (void)releaseActiveCalls API_AVAILABLE(macos(10.7));
- (void)releaseCall:(int)index API_AVAILABLE(macos(10.7));
- (void)holdCall API_AVAILABLE(macos(10.7));
- (void)placeAllOthersOnHold:(int)index API_AVAILABLE(macos(10.7));
- (void)addHeldCall API_AVAILABLE(macos(10.7));
- (void)callTransfer API_AVAILABLE(macos(10.7));
- (void)transferAudioToComputer API_AVAILABLE(macos(10.7));
- (void)transferAudioToPhone API_AVAILABLE(macos(10.7));
- (void)sendSMS:(NSString *)aNumber message:(NSString *)aMessage API_AVAILABLE(macos(10.7));
- (void)sendATCommand:(NSString *)atCommand API_AVAILABLE(macos(10.7));
- (void)sendATCommand:(NSString *)atCommand timeout:(float)timeout selector:(SEL)selector target:(id)target API_AVAILABLE(macos(10.7));
@end

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothHandsFreeDeviceDelegate <IOBluetoothHandsFreeDelegate>
@optional
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device isServiceAvailable:(NSNumber *)isServiceAvailable API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device isCallActive:(NSNumber *)isCallActive API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device callSetupMode:(NSNumber *)callSetupMode API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device callHoldState:(NSNumber *)callHoldState API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device signalStrength:(NSNumber *)signalStrength API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device isRoaming:(NSNumber *)isRoaming API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device batteryCharge:(NSNumber *)batteryCharge API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device incomingCallFrom:(NSString *)number API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device ringAttempt:(NSNumber *)ringAttempt API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device currentCall:(NSDictionary *)currentCall API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device subscriberNumber:(NSString *)subscriberNumber API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device incomingSMS:(NSDictionary *)sms API_AVAILABLE(macos(10.7));
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device unhandledResultCode:(NSString *)resultCode API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif

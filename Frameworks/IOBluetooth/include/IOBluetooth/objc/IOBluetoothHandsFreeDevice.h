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

/// Plays the hands-free device for a phone.
API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothHandsFreeDevice : IOBluetoothHandsFree {
@protected
    BOOL _rejectSCOConnection;
    int _ringAttempt;
    BOOL _outstandingCommand;
    IOBluetoothHandsFreeDeviceExpansion *_expansion;
    NSMutableArray *_commandQueue;
}
/// Makes one for a phone.
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id)delegate API_AVAILABLE(macos(10.7));
/// Calls a number.
- (void)dialNumber:(NSString *)aNumber API_AVAILABLE(macos(10.7));
/// Calls a number that the phone has kept.
- (void)memoryDial:(int)memoryLocation API_AVAILABLE(macos(10.7));
/// Calls the last number again.
- (void)redial API_AVAILABLE(macos(10.7));
/// Ends the call.
- (void)endCall API_AVAILABLE(macos(10.7));
/// Takes the call here.
- (void)acceptCall API_AVAILABLE(macos(10.7));
/// Takes the call on the phone.
- (void)acceptCallOnPhone API_AVAILABLE(macos(10.7));
/// Sends a tone.
- (void)sendDTMF:(NSString *)character API_AVAILABLE(macos(10.7));
/// Asks for the phone's number.
- (void)subscriberNumber API_AVAILABLE(macos(10.7));
/// Asks for the calls there are.
- (void)currentCallList API_AVAILABLE(macos(10.7));
/// Ends the calls that are held.
- (void)releaseHeldCalls API_AVAILABLE(macos(10.7));
/// Ends the active calls and takes the other.
- (void)releaseActiveCalls API_AVAILABLE(macos(10.7));
/// Ends one call.
- (void)releaseCall:(int)index API_AVAILABLE(macos(10.7));
/// Holds the active calls and takes the other.
- (void)holdCall API_AVAILABLE(macos(10.7));
/// Holds all calls but one.
- (void)placeAllOthersOnHold:(int)index API_AVAILABLE(macos(10.7));
/// Adds the held call to the active one.
- (void)addHeldCall API_AVAILABLE(macos(10.7));
/// Connects the two others and leaves.
- (void)callTransfer API_AVAILABLE(macos(10.7));
/// Brings the sound here.
- (void)transferAudioToComputer API_AVAILABLE(macos(10.7));
/// Brings the sound to the phone.
- (void)transferAudioToPhone API_AVAILABLE(macos(10.7));
/// Sends a message to a number.
- (void)sendSMS:(NSString *)aNumber message:(NSString *)aMessage API_AVAILABLE(macos(10.7));
/// Sends a command.
- (void)sendATCommand:(NSString *)atCommand API_AVAILABLE(macos(10.7));
/// Sends a command, and calls a method with the answer.
- (void)sendATCommand:(NSString *)atCommand timeout:(float)timeout selector:(SEL)selector target:(id)target API_AVAILABLE(macos(10.7));
@end

/// Is told what the phone does.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothHandsFreeDeviceDelegate <IOBluetoothHandsFreeDelegate>
@optional
/// Whether there is a network.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device isServiceAvailable:(NSNumber *)isServiceAvailable API_AVAILABLE(macos(10.7));
/// Whether there is a call.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device isCallActive:(NSNumber *)isCallActive API_AVAILABLE(macos(10.7));
/// How far a call has come.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device callSetupMode:(NSNumber *)callSetupMode API_AVAILABLE(macos(10.7));
/// Whether calls are held.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device callHoldState:(NSNumber *)callHoldState API_AVAILABLE(macos(10.7));
/// How strong the network is.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device signalStrength:(NSNumber *)signalStrength API_AVAILABLE(macos(10.7));
/// Whether the network is another's.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device isRoaming:(NSNumber *)isRoaming API_AVAILABLE(macos(10.7));
/// How full the battery is.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device batteryCharge:(NSNumber *)batteryCharge API_AVAILABLE(macos(10.7));
/// Who calls.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device incomingCallFrom:(NSString *)number API_AVAILABLE(macos(10.7));
/// It rings.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device ringAttempt:(NSNumber *)ringAttempt API_AVAILABLE(macos(10.7));
/// One of the calls there are.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device currentCall:(NSDictionary *)currentCall API_AVAILABLE(macos(10.7));
/// The phone's number.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device subscriberNumber:(NSString *)subscriberNumber API_AVAILABLE(macos(10.7));
/// A message has come.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device incomingSMS:(NSDictionary *)sms API_AVAILABLE(macos(10.7));
/// The phone sent something else.
- (void)handsFree:(IOBluetoothHandsFreeDevice *)device unhandledResultCode:(NSString *)resultCode API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif

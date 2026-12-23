#pragma once
#include <os/availability.h>
#import <IOKit/IOReturn.h>
#import <IOBluetooth/Bluetooth.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Is told how pairing goes.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothDevicePairDelegate <NSObject>
@optional
/// It has started.
- (void)devicePairingStarted:(id)sender;
/// It is connecting.
- (void)devicePairingConnecting:(id)sender;
/// It is connected.
- (void)devicePairingConnected:(id)sender;
/// The device wants a code.
- (void)devicePairingPINCodeRequest:(id)sender;
/// The user has to say whether both show the same number.
- (void)devicePairingUserConfirmationRequest:(id)sender numericValue:(BluetoothNumericValue)numericValue;
/// The user has to type a number on the device.
- (void)devicePairingUserPasskeyNotification:(id)sender passkey:(BluetoothPasskey)passkey;
/// It has ended.
- (void)devicePairingFinished:(id)sender error:(IOReturn)error;
/// Simple pairing has ended.
- (void)deviceSimplePairingComplete:(id)sender status:(BluetoothHCIEventStatus)status;
@end

@class IOBluetoothDevice;
@class NSString;
@protocol CBCentralManagerDelegate;

/// Makes a key with a device.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothDevicePair : NSObject <CBCentralManagerDelegate> {
@protected
    IOBluetoothDevice *_device;
    BOOL _busy;
    BOOL _isHandlerSetup;
    BOOL _triedSpecNULLPIN;
    BOOL _SDPQueryComplete;
    IOReturn _connectionCompleteStatus;
    uint32_t _totalAttempts;
    id _expansion;
}
/// Is told of everything.
@property (weak) id delegate;
/// Makes one for a device.
+ (instancetype)pairWithDevice:(IOBluetoothDevice *)device;
/// Starts.
- (IOReturn)start;
/// Stops.
- (void)stop;
/// The device.
- (IOBluetoothDevice *)device;
/// Sets the device.
- (void)setDevice:(IOBluetoothDevice *)inDevice;
/// Gives the code.
- (void)replyPINCode:(ByteCount)PINCodeSize PINCode:(BluetoothPINCode *)PINCode;
/// Says whether both show the same number.
- (void)replyUserConfirmation:(BOOL)reply;
@end

#ifdef __cplusplus
}
#endif

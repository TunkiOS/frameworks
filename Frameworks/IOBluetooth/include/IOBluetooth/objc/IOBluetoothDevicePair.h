#pragma once
#include <os/availability.h>
#import <IOKit/IOReturn.h>
#import <IOBluetooth/Bluetooth.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothDevicePairDelegate <NSObject>
@optional
- (void)devicePairingStarted:(id)sender;
- (void)devicePairingConnecting:(id)sender;
- (void)devicePairingConnected:(id)sender;
- (void)devicePairingPINCodeRequest:(id)sender;
- (void)devicePairingUserConfirmationRequest:(id)sender numericValue:(BluetoothNumericValue)numericValue;
- (void)devicePairingUserPasskeyNotification:(id)sender passkey:(BluetoothPasskey)passkey;
- (void)devicePairingFinished:(id)sender error:(IOReturn)error;
- (void)deviceSimplePairingComplete:(id)sender status:(BluetoothHCIEventStatus)status;
@end

@class IOBluetoothDevice;
@class NSString;
@protocol CBCentralManagerDelegate;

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
@property (weak) id delegate;
+ (instancetype)pairWithDevice:(IOBluetoothDevice *)device;
- (IOReturn)start;
- (void)stop;
- (IOBluetoothDevice *)device;
- (void)setDevice:(IOBluetoothDevice *)inDevice;
- (void)replyPINCode:(ByteCount)PINCodeSize PINCode:(BluetoothPINCode *)PINCode;
- (void)replyUserConfirmation:(BOOL)reply;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <IOBluetooth/objc/IOBluetoothHandsFree.h>

@class IOBluetoothHandsFreeAudioGatewayExpansion;

#ifdef __cplusplus
extern "C" {
#endif

/// Plays the phone for a hands-free device.
API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothHandsFreeAudioGateway : IOBluetoothHandsFree {
@protected
    BOOL _indicatorMode;
    BOOL _indicatorEventReporting;
    IOBluetoothHandsFreeAudioGatewayExpansion *_expansion;
}
/// Makes one for a device.
- (instancetype)initWithDevice:(IOBluetoothDevice *)device delegate:(id)inDelegate API_AVAILABLE(macos(10.7));
/// Adds an indicator with a lowest and a highest value.
- (void)createIndicator:(NSString *)indicatorName min:(int)minValue max:(int)maxValue currentValue:(int)currentValue API_AVAILABLE(macos(10.7));
/// Answers a command.
- (void)processATCommand:(NSString *)atCommand API_AVAILABLE(macos(10.7));
/// Sends OK.
- (void)sendOKResponse API_AVAILABLE(macos(10.7));
/// Sends an answer and OK.
- (void)sendResponse:(NSString *)response API_AVAILABLE(macos(10.7));
/// Sends an answer, with OK or without.
- (void)sendResponse:(NSString *)response withOK:(BOOL)withOK API_AVAILABLE(macos(10.7));
@end

/// Is told what the hands-free device wants.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothHandsFreeAudioGatewayDelegate
@optional
/// To end the call.
- (void)handsFree:(IOBluetoothHandsFreeAudioGateway *)device hangup:(NSNumber *)hangup API_AVAILABLE(macos(10.7));
/// To call the last number again.
- (void)handsFree:(IOBluetoothHandsFreeAudioGateway *)device redial:(NSNumber *)redial API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif

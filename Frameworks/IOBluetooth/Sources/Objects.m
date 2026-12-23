#import "Bridge.h"

// The headers only name this protocol, which is CoreBluetooth's.
@protocol CBCentralManagerDelegate
@end

@implementation IOBluetoothObject
// The objects stand for things there is one of.
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

// The computer's controller.
@implementation IOBluetoothHostController
@synthesize delegate;

// nil on a computer without one.
+ (instancetype)defaultController {
    static IOBluetoothHostController *controller;
    static dispatch_once_t once;
    if (!BTController()) return nil;
    dispatch_once(&once, ^{ controller = [IOBluetoothHostController new]; });
    return controller;
}

- (BluetoothHCIPowerState)powerState {
    return [BTController()[@"powered"] boolValue] ? kBluetoothHCIPowerStateON : kBluetoothHCIPowerStateOFF;
}

- (BluetoothClassOfDevice)classOfDevice { return [BTController()[@"class"] unsignedIntValue]; }
- (IOReturn)setClassOfDevice:(BluetoothClassOfDevice)classOfDevice forTimeInterval:(NSTimeInterval)seconds { return kIOReturnUnsupported; }
- (NSString *)addressAsString { return BTController()[@"address"]; }
- (NSString *)nameAsString { return BTController()[@"name"]; }

@end

// A pairing that the program began. What the device needs of the user is asked of the delegate, and refused if that doesn't
// have the method for it.
@implementation IOBluetoothDevicePair {
    id _pairing;
}
@synthesize delegate;

+ (instancetype)pairWithDevice:(IOBluetoothDevice *)device {
    IOBluetoothDevicePair *pair = [self new];
    pair.device = device;
    return pair;
}

- (IOReturn)start {
    if (!_device) return kIOReturnBadArgument;
    if (!_pairing) {
        // It keeps this object until it has ended.
        _pairing = BTPairingCreate(_device.addressString, ^(NSString *event, uint32_t number, IOReturn status) {
            [self receive:event number:number status:status];
        });
    }
    IOReturn status = BTPairingStart(_pairing);
    if (status != kIOReturnSuccess) _pairing = nil;
    return status;
}

- (void)receive:(NSString *)event number:(uint32_t)number status:(IOReturn)status {
    id pairing = _pairing;
    if (!pairing) return;
    id<IOBluetoothDevicePairDelegate> target = self.delegate;
    if ([event isEqual:@"started"]) {
        if ([target respondsToSelector:@selector(devicePairingStarted:)]) [target devicePairingStarted:self];
    } else if ([event isEqual:@"connecting"]) {
        if ([target respondsToSelector:@selector(devicePairingConnecting:)]) [target devicePairingConnecting:self];
    } else if ([event isEqual:@"connected"]) {
        if ([target respondsToSelector:@selector(devicePairingConnected:)]) [target devicePairingConnected:self];
    } else if ([event isEqual:@"code"]) {
        if ([target respondsToSelector:@selector(devicePairingPINCodeRequest:)]) [target devicePairingPINCodeRequest:self];
        else BTPairingReplyCode(pairing, NULL, 0);
    } else if ([event isEqual:@"confirmation"]) {
        if ([target respondsToSelector:@selector(devicePairingUserConfirmationRequest:numericValue:)]) {
            [target devicePairingUserConfirmationRequest:self numericValue:number];
        } else {
            BTPairingReplyIsSame(pairing, NO);
        }
    } else if ([event isEqual:@"typing"]) {
        if ([target respondsToSelector:@selector(devicePairingUserPasskeyNotification:passkey:)]) {
            [target devicePairingUserPasskeyNotification:self passkey:number];
        }
    } else if ([event isEqual:@"finished"]) {
        _pairing = nil;
        if (number && [target respondsToSelector:@selector(deviceSimplePairingComplete:status:)]) {
            [target deviceSimplePairingComplete:self status:status == kIOReturnSuccess ? kBluetoothHCIErrorSuccess : kBluetoothHCIErrorAuthenticationFailure];
        }
        if ([target respondsToSelector:@selector(devicePairingFinished:error:)]) [target devicePairingFinished:self error:status];
    }
}

- (void)stop {
    id pairing = _pairing;
    _pairing = nil;
    self.delegate = nil;
    if (pairing) BTPairingStop(pairing);
}

- (IOBluetoothDevice *)device { return _device; }
- (void)setDevice:(IOBluetoothDevice *)inDevice { _device = inDevice; }

- (void)replyPINCode:(ByteCount)PINCodeSize PINCode:(BluetoothPINCode *)PINCode {
    if (_pairing) BTPairingReplyCode(_pairing, PINCode ? PINCode->data : NULL, MIN(PINCodeSize, sizeof PINCode->data));
}

- (void)replyUserConfirmation:(BOOL)reply {
    if (_pairing) BTPairingReplyIsSame(_pairing, reply);
}

@end

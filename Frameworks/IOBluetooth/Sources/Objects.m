#import "Bridge.h"

// The headers only name this protocol, which is CoreBluetooth's.
@protocol CBCentralManagerDelegate
@end

@implementation IOBluetoothObject
// The objects stand for things there is one of.
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@implementation IOBluetoothUserNotification
- (void)unregister {}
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

// Pairing needs a person to confirm it, which there is no way to ask for here, so none begins.
@implementation IOBluetoothDevicePair
@synthesize delegate;

+ (instancetype)pairWithDevice:(IOBluetoothDevice *)device {
    IOBluetoothDevicePair *pair = [self new];
    pair.device = device;
    return pair;
}

- (IOReturn)start { return kIOReturnUnsupported; }
- (void)stop { self.delegate = nil; }
- (IOBluetoothDevice *)device { return _device; }
- (void)setDevice:(IOBluetoothDevice *)inDevice { _device = inDevice; }
- (void)replyPINCode:(ByteCount)PINCodeSize PINCode:(BluetoothPINCode *)PINCode {}
- (void)replyUserConfirmation:(BOOL)reply {}

@end

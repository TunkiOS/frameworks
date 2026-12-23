#import "Bridge.h"

// The channels to a device. None can be opened, so there are no objects of these classes but those a program makes
// itself, which are closed.

@implementation IOBluetoothL2CAPChannel

+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector { return nil; }
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object
                                                            selector:(SEL)selector
                                                             withPSM:(BluetoothL2CAPPSM)psm
                                                           direction:(IOBluetoothUserNotificationChannelDirection)inDirection {
    return nil;
}
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)selector { return nil; }
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID { return nil; }

- (IOReturn)closeChannel { return kIOReturnNotOpen; }
- (IOReturn)requestRemoteMTU:(BluetoothL2CAPMTU)remoteMTU { return kIOReturnNotOpen; }
- (IOReturn)writeAsyncTrap:(void *)data length:(UInt16)length refcon:(void *)refcon { return kIOReturnNotOpen; }
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon { return kIOReturnNotOpen; }
- (IOReturn)writeSync:(void *)data length:(UInt16)length { return kIOReturnNotOpen; }
- (IOReturn)setDelegate:(id)channelDelegate { return kIOReturnNotOpen; }
- (IOReturn)setDelegate:(id)channelDelegate withConfiguration:(NSDictionary *)channelConfiguration { return kIOReturnNotOpen; }

- (id)delegate { return nil; }
- (IOBluetoothDevice *)device { return nil; }
- (IOBluetoothDevice *)getDevice { return nil; }
- (BOOL)isIncoming { return NO; }
- (BluetoothL2CAPMTU)outgoingMTU { return 0; }
- (BluetoothL2CAPMTU)getOutgoingMTU { return 0; }
- (BluetoothL2CAPMTU)incomingMTU { return 0; }
- (BluetoothL2CAPMTU)getIncomingMTU { return 0; }
- (IOBluetoothObjectID)objectID { return 0; }
- (IOBluetoothObjectID)getObjectID { return 0; }
- (BluetoothL2CAPPSM)PSM { return 0; }
- (BluetoothL2CAPPSM)getPSM { return 0; }
- (BluetoothL2CAPChannelID)localChannelID { return 0; }
- (BluetoothL2CAPChannelID)getLocalChannelID { return 0; }
- (BluetoothL2CAPChannelID)remoteChannelID { return 0; }
- (BluetoothL2CAPChannelID)getRemoteChannelID { return 0; }

@end

@implementation IOBluetoothRFCOMMChannel

+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector { return nil; }
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object
                                                            selector:(SEL)selector
                                                       withChannelID:(BluetoothRFCOMMChannelID)channelID
                                                           direction:(IOBluetoothUserNotificationChannelDirection)inDirection {
    return nil;
}
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)selector { return nil; }
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID { return nil; }
+ (instancetype)withRFCOMMChannelRef:(IOBluetoothRFCOMMChannelRef)channel { return (__bridge IOBluetoothRFCOMMChannel *)(void *)channel; }
- (IOBluetoothRFCOMMChannelRef)getRFCOMMChannelRef { return (IOBluetoothRFCOMMChannelRef)(__bridge void *)self; }

- (IOReturn)closeChannel { return kIOReturnNotOpen; }
- (IOReturn)write:(void *)data length:(UInt16)length sleep:(BOOL)sleep { return kIOReturnNotOpen; }
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon { return kIOReturnNotOpen; }
- (IOReturn)writeSync:(void *)data length:(UInt16)length { return kIOReturnNotOpen; }
- (IOReturn)writeSimple:(void *)data length:(UInt16)length sleep:(BOOL)sleep bytesSent:(UInt32 *)numBytesSent {
    if (numBytesSent) *numBytesSent = 0;
    return kIOReturnNotOpen;
}
- (IOReturn)setSerialParameters:(UInt32)speed dataBits:(UInt8)nBits parity:(BluetoothRFCOMMParityType)parity stopBits:(UInt8)bitStop {
    return kIOReturnNotOpen;
}
- (IOReturn)sendRemoteLineStatus:(BluetoothRFCOMMLineStatus)lineStatus { return kIOReturnNotOpen; }
- (IOReturn)setDelegate:(id)delegate { return kIOReturnNotOpen; }

- (id)delegate { return nil; }
- (BOOL)isOpen { return NO; }
- (BOOL)isIncoming { return NO; }
- (BOOL)isTransmissionPaused { return NO; }
- (BluetoothRFCOMMMTU)getMTU { return 0; }
- (BluetoothRFCOMMChannelID)getChannelID { return 0; }
- (IOBluetoothDevice *)getDevice { return nil; }
- (IOBluetoothObjectID)getObjectID { return 0; }

@end

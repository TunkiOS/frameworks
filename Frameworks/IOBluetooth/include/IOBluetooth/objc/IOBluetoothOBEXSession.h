#pragma once
#include <os/availability.h>
#import <IOKit/IOKitLib.h>
#import <IOBluetooth/objc/IOBluetoothRFCOMMChannel.h>
#import <IOBluetooth/objc/IOBluetoothSDPServiceRecord.h>
#import <IOBluetooth/IOBluetoothUserLib.h>
#import <IOBluetooth/OBEX.h>
#import <IOBluetooth/OBEXBluetooth.h>
#import <IOBluetooth/objc/OBEXSession.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A session for objects over Bluetooth.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothOBEXSession : OBEXSession <IOBluetoothRFCOMMChannelDelegate> {
@protected
    IOBluetoothDevice *mDevice;
    BluetoothRFCOMMChannelID mRFCOMMChannelID;
    IOBluetoothRFCOMMChannel *mRFCOMMChannel;
    UInt8 *outBuffer;
    size_t bufferSize;
    size_t currentOffsetInBuffer;
    BOOL waitingForRfcommSpace;
    uint32_t mOpenConnectionTimeout;
    SEL mOpenConnectionSelector;
    id mOpenConnectionSelectorTarget;
    void *mOpenConnectionRefCon;
    IOBluetoothOBEXSessionOpenConnectionCallback mOpenConnectionCallback;
    void *mOpenConnectionCallbackRefCon;
}
/// Makes one with a service.
+ (instancetype)withSDPServiceRecord:(IOBluetoothSDPServiceRecord *)inSDPServiceRecord;
/// Makes one with a channel of a device.
+ (instancetype)withDevice:(IOBluetoothDevice *)inDevice channelID:(BluetoothRFCOMMChannelID)inRFCOMMChannelID;
/// Makes one of a channel that another device opened.
+ (instancetype)withIncomingRFCOMMChannel:(IOBluetoothRFCOMMChannel *)inChannel eventSelector:(SEL)inEventSelector selectorTarget:(id)inEventSelectorTarget refCon:(void *)inUserRefCon;
/// Makes one with a service.
- (instancetype)initWithSDPServiceRecord:(IOBluetoothSDPServiceRecord *)inSDPServiceRecord;
/// Makes one with a channel of a device.
- (instancetype)initWithDevice:(IOBluetoothDevice *)inDevice channelID:(BluetoothRFCOMMChannelID)inChannelID;
/// Makes one of a channel that another device opened.
- (instancetype)initWithIncomingRFCOMMChannel:(IOBluetoothRFCOMMChannel *)inChannel eventSelector:(SEL)inEventSelector selectorTarget:(id)inEventSelectorTarget refCon:(void *)inUserRefCon;
/// Its channel.
- (IOBluetoothRFCOMMChannel *)getRFCOMMChannel;
/// The device.
- (IOBluetoothDevice *)getDevice;
/// Sends what is waiting.
- (IOReturn)sendBufferTroughChannel;
/// Goes on sending.
- (void)restartTransmission;
/// Whether the other device is a Mac.
- (BOOL)isSessionTargetAMac;
/// Opens its connection, and calls a method later.
- (OBEXError)openTransportConnection:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
/// Whether its connection is open.
- (Boolean)hasOpenTransportConnection;
/// Closes its connection.
- (OBEXError)closeTransportConnection;
/// Sends bytes as they are.
- (OBEXError)sendDataToTransport:(void *)inDataToSend dataLength:(size_t)inDataLength;
/// Sets what is called when it has its channel.
- (void)setOpenTransportConnectionAsyncSelector:(SEL)inSelector target:(id)inSelectorTarget refCon:(void *)inUserRefCon;
/// Sets the function that is called when it has its channel.
- (void)setOBEXSessionOpenConnectionCallback:(IOBluetoothOBEXSessionOpenConnectionCallback)inCallback refCon:(void *)inUserRefCon;
@end

#ifdef __cplusplus
}
#endif

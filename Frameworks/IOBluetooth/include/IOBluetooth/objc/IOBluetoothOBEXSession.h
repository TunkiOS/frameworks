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
+ (instancetype)withSDPServiceRecord:(IOBluetoothSDPServiceRecord *)inSDPServiceRecord;
+ (instancetype)withDevice:(IOBluetoothDevice *)inDevice channelID:(BluetoothRFCOMMChannelID)inRFCOMMChannelID;
+ (instancetype)withIncomingRFCOMMChannel:(IOBluetoothRFCOMMChannel *)inChannel eventSelector:(SEL)inEventSelector selectorTarget:(id)inEventSelectorTarget refCon:(void *)inUserRefCon;
- (instancetype)initWithSDPServiceRecord:(IOBluetoothSDPServiceRecord *)inSDPServiceRecord;
- (instancetype)initWithDevice:(IOBluetoothDevice *)inDevice channelID:(BluetoothRFCOMMChannelID)inChannelID;
- (instancetype)initWithIncomingRFCOMMChannel:(IOBluetoothRFCOMMChannel *)inChannel eventSelector:(SEL)inEventSelector selectorTarget:(id)inEventSelectorTarget refCon:(void *)inUserRefCon;
- (IOBluetoothRFCOMMChannel *)getRFCOMMChannel;
- (IOBluetoothDevice *)getDevice;
- (IOReturn)sendBufferTroughChannel;
- (void)restartTransmission;
- (BOOL)isSessionTargetAMac;
- (OBEXError)openTransportConnection:(SEL)inSelector selectorTarget:(id)inTarget refCon:(void *)inUserRefCon;
- (Boolean)hasOpenTransportConnection;
- (OBEXError)closeTransportConnection;
- (OBEXError)sendDataToTransport:(void *)inDataToSend dataLength:(size_t)inDataLength;
- (void)setOpenTransportConnectionAsyncSelector:(SEL)inSelector target:(id)inSelectorTarget refCon:(void *)inUserRefCon;
- (void)setOBEXSessionOpenConnectionCallback:(IOBluetoothOBEXSessionOpenConnectionCallback)inCallback refCon:(void *)inUserRefCon;
@end

#ifdef __cplusplus
}
#endif

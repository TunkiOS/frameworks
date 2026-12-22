#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <IOKit/IODataQueueShared.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>
#import <IOBluetooth/objc/IOBluetoothObject.h>
#import <IOBluetooth/objc/IOBluetoothUserNotification.h>

@class IOBluetoothDevice;
@class IOBluetoothL2CAPChannel;
@class IOBluetoothRFCOMMConnection;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothRFCOMMChannel : IOBluetoothObject <NSPortDelegate, NSStreamDelegate> {
@protected
    BOOL mChannelIsOpen;
    UInt16 mMTU;
    BOOL mIsIncoming;
    IOBluetoothDevice *mDevice;
    IOBluetoothL2CAPChannel *mL2Channel;
    NSPort *mDataAvailablePort;
    IODataQueueMemory *mIncomingDataQueue;
    id delegate;
    id mIncomingDataListener;
    void *mIncomingDataListenerRefCon;
    id mEventDataListener;
    void *mEventDataListenerRefCon;
    IOBluetoothObjectID mObjectID;
    BluetoothRFCOMMChannelID mChannelID;
    void *_mReserved;
}
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector;
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector withChannelID:(BluetoothRFCOMMChannelID)channelID direction:(IOBluetoothUserNotificationChannelDirection)inDirection;
+ (instancetype)withRFCOMMChannelRef:(IOBluetoothRFCOMMChannelRef)rfcommChannelRef;
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID;
- (IOBluetoothRFCOMMChannelRef)getRFCOMMChannelRef;
- (IOReturn)closeChannel;
- (BOOL)isOpen;
- (BluetoothRFCOMMMTU)getMTU;
- (BOOL)isTransmissionPaused;
- (IOReturn)write:(void *)data length:(UInt16)length sleep:(BOOL)sleep API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon;
- (IOReturn)writeSync:(void *)data length:(UInt16)length;
- (IOReturn)writeSimple:(void *)data length:(UInt16)length sleep:(BOOL)sleep bytesSent:(UInt32 *)numBytesSent API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
- (IOReturn)setSerialParameters:(UInt32)speed dataBits:(UInt8)nBits parity:(BluetoothRFCOMMParityType)parity stopBits:(UInt8)bitStop;
- (IOReturn)sendRemoteLineStatus:(BluetoothRFCOMMLineStatus)lineStatus;
- (IOReturn)setDelegate:(id)delegate;
- (id)delegate;
- (BluetoothRFCOMMChannelID)getChannelID;
- (BOOL)isIncoming;
- (IOBluetoothDevice *)getDevice;
- (IOBluetoothObjectID)getObjectID;
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)inSelector;
@end

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothRFCOMMChannelDelegate
@optional
- (void)rfcommChannelData:(IOBluetoothRFCOMMChannel *)rfcommChannel data:(void *)dataPointer length:(size_t)dataLength;
- (void)rfcommChannelOpenComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel status:(IOReturn)error;
- (void)rfcommChannelClosed:(IOBluetoothRFCOMMChannel *)rfcommChannel;
- (void)rfcommChannelControlSignalsChanged:(IOBluetoothRFCOMMChannel *)rfcommChannel;
- (void)rfcommChannelFlowControlChanged:(IOBluetoothRFCOMMChannel *)rfcommChannel;
- (void)rfcommChannelWriteComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel refcon:(void *)refcon status:(IOReturn)error;
- (void)rfcommChannelWriteComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel refcon:(void *)refcon status:(IOReturn)error bytesWritten:(size_t)length;
- (void)rfcommChannelQueueSpaceAvailable:(IOBluetoothRFCOMMChannel *)rfcommChannel;
@end

#ifdef __cplusplus
}
#endif

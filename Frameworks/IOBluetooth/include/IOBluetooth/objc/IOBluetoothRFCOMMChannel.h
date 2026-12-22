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

/// A channel that is like a serial line.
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
/// Has a method called when any channel opens.
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector;
/// Has a method called when a channel with a number opens, from one side or both.
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector withChannelID:(BluetoothRFCOMMChannelID)channelID direction:(IOBluetoothUserNotificationChannelDirection)inDirection;
/// The channel of a reference for C.
+ (instancetype)withRFCOMMChannelRef:(IOBluetoothRFCOMMChannelRef)rfcommChannelRef;
/// The channel with a number.
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID;
/// A reference for C.
- (IOBluetoothRFCOMMChannelRef)getRFCOMMChannelRef;
/// Closes it.
- (IOReturn)closeChannel;
/// Whether it is open.
- (BOOL)isOpen;
/// How many bytes can be sent at once.
- (BluetoothRFCOMMMTU)getMTU;
/// Whether the other device can't take more now.
- (BOOL)isTransmissionPaused;
/// Sends data, the older way.
- (IOReturn)write:(void *)data length:(UInt16)length sleep:(BOOL)sleep API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Sends data, and tells the delegate later.
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon;
/// Sends data, and waits.
- (IOReturn)writeSync:(void *)data length:(UInt16)length;
/// Sends any amount of data, the older way.
- (IOReturn)writeSimple:(void *)data length:(UInt16)length sleep:(BOOL)sleep bytesSent:(UInt32 *)numBytesSent API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Sets how the serial line works.
- (IOReturn)setSerialParameters:(UInt32)speed dataBits:(UInt8)nBits parity:(BluetoothRFCOMMParityType)parity stopBits:(UInt8)bitStop;
/// Tells the other device how the line is.
- (IOReturn)sendRemoteLineStatus:(BluetoothRFCOMMLineStatus)lineStatus;
/// Sets what is told of everything.
- (IOReturn)setDelegate:(id)delegate;
/// Is told of everything.
- (id)delegate;
/// Its number.
- (BluetoothRFCOMMChannelID)getChannelID;
/// Whether the other device opened it.
- (BOOL)isIncoming;
/// The device.
- (IOBluetoothDevice *)getDevice;
/// Its number.
- (IOBluetoothObjectID)getObjectID;
/// Has a method called when it closes.
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)inSelector;
@end

/// Is told what a channel does.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothRFCOMMChannelDelegate
@optional
/// Data has come.
- (void)rfcommChannelData:(IOBluetoothRFCOMMChannel *)rfcommChannel data:(void *)dataPointer length:(size_t)dataLength;
/// It is open, or that failed.
- (void)rfcommChannelOpenComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel status:(IOReturn)error;
/// It has closed.
- (void)rfcommChannelClosed:(IOBluetoothRFCOMMChannel *)rfcommChannel;
/// The signals of the serial line have changed.
- (void)rfcommChannelControlSignalsChanged:(IOBluetoothRFCOMMChannel *)rfcommChannel;
/// It can send again, or no longer.
- (void)rfcommChannelFlowControlChanged:(IOBluetoothRFCOMMChannel *)rfcommChannel;
/// Data was sent, or that failed.
- (void)rfcommChannelWriteComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel refcon:(void *)refcon status:(IOReturn)error;
/// Data was sent, or that failed, and how many bytes.
- (void)rfcommChannelWriteComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel refcon:(void *)refcon status:(IOReturn)error bytesWritten:(size_t)length;
/// More can be sent.
- (void)rfcommChannelQueueSpaceAvailable:(IOBluetoothRFCOMMChannel *)rfcommChannel;
@end

#ifdef __cplusplus
}
#endif

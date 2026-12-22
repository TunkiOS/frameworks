#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IOKit/IOKitLib.h>
#import <IOKit/IODataQueueShared.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>
#import <IOBluetooth/objc/IOBluetoothDevice.h>
#import <IOBluetooth/objc/IOBluetoothObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What has happened to a channel.
enum IOBluetoothL2CAPChannelEventType {
    /// What has happened: data.
    kIOBluetoothL2CAPChannelEventTypeData = 1,
    /// What has happened: open complete.
    kIOBluetoothL2CAPChannelEventTypeOpenComplete = 2,
    /// What has happened: closed.
    kIOBluetoothL2CAPChannelEventTypeClosed = 3,
    /// What has happened: reconfigured.
    kIOBluetoothL2CAPChannelEventTypeReconfigured = 4,
    /// What has happened: write complete.
    kIOBluetoothL2CAPChannelEventTypeWriteComplete = 5,
    /// What has happened: queue space available.
    kIOBluetoothL2CAPChannelEventTypeQueueSpaceAvailable = 6
};
typedef enum IOBluetoothL2CAPChannelEventType IOBluetoothL2CAPChannelEventType;

/// Data that has come.
struct IOBluetoothL2CAPChannelDataBlock {
    /// The bytes.
    void *dataPtr;
    /// How many bytes there are.
    size_t dataSize;
};
typedef struct IOBluetoothL2CAPChannelDataBlock IOBluetoothL2CAPChannelDataBlock;

/// Something that has happened to a channel.
struct IOBluetoothL2CAPChannelEvent {
    /// What happened.
    IOBluetoothL2CAPChannelEventType eventType;
    union {
        /// The bytes.
        IOBluetoothL2CAPChannelDataBlock data;
        /// What the program gave when it wrote.
        void *writeRefCon;
        /// Not used.
        UInt8 padding[32];
    /// What belongs to the kind of event.
    } u;
    /// Whether it worked.
    IOReturn status;
};
typedef struct IOBluetoothL2CAPChannelEvent IOBluetoothL2CAPChannelEvent;
/// Called when data has come, the older way.
typedef void (*IOBluetoothL2CAPChannelIncomingDataListener)(IOBluetoothL2CAPChannelRef, void *, UInt16, void *);
/// Called when something has happened to a channel, the older way.
typedef void (*IOBluetoothL2CAPChannelIncomingEventListener)(IOBluetoothL2CAPChannelRef, void *, IOBluetoothL2CAPChannelEvent *);

/// A channel for packets.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothL2CAPChannel : IOBluetoothObject <NSPortDelegate> {
@protected
    NSPort *mDataAvailablePort;
    IODataQueueMemory *mIncomingDataQueue;
    IOBluetoothDevice *mDevice;
    BOOL mIncomingChannel;
    id mL2CAPChannelConnectionHandler;
    IOBluetoothL2CAPChannelIncomingDataListener mIncomingDataListener;
    void *mIncomingDataListenerRefCon;
    IOBluetoothL2CAPChannelIncomingEventListener mEventDataListener;
    void *mEventDataListenerRefCon;
    BluetoothL2CAPPSM mChannelPSM;
    BluetoothL2CAPChannelID mLocalChannelID;
    BluetoothL2CAPChannelID mRemoteChannelID;
    BOOL mIsClosed;
    IOBluetoothObjectID mObjectID;
    id _mReserved;
}
/// Has a method called when any channel opens.
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector;
/// Has a method called when a channel of a protocol opens, from one side or both.
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector withPSM:(BluetoothL2CAPPSM)psm direction:(IOBluetoothUserNotificationChannelDirection)inDirection;
/// The channel with a number.
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID;
/// Closes it.
- (IOReturn)closeChannel;
/// How many bytes can be sent at once.
@property (readonly) BluetoothL2CAPMTU outgoingMTU;
/// How many bytes can be sent at once, the older way.
- (BluetoothL2CAPMTU)getOutgoingMTU API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// How many bytes can come at once.
@property (readonly) BluetoothL2CAPMTU incomingMTU;
/// How many bytes can come at once, the older way.
- (BluetoothL2CAPMTU)getIncomingMTU API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Asks to send more bytes at once.
- (IOReturn)requestRemoteMTU:(BluetoothL2CAPMTU)remoteMTU;
/// Sends data, and tells the delegate later.
- (IOReturn)writeAsyncTrap:(void *)data length:(UInt16)length refcon:(void *)refcon;
/// Sends data, and tells the delegate later.
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon;
/// Sends data, and waits.
- (IOReturn)writeSync:(void *)data length:(UInt16)length;
/// Sets what is told of everything.
- (IOReturn)setDelegate:(id)channelDelegate;
/// Sets what is told of everything, and the settings.
- (IOReturn)setDelegate:(id)channelDelegate withConfiguration:(NSDictionary *)channelConfiguration;
/// Is told of everything.
- (id)delegate;
/// The device.
@property (readonly, retain) IOBluetoothDevice *device;
/// The device.
- (IOBluetoothDevice *)getDevice API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Its number.
@property (readonly, assign) IOBluetoothObjectID objectID;
/// Its number.
- (IOBluetoothObjectID)getObjectID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// The number of its protocol.
@property (readonly, assign) BluetoothL2CAPPSM PSM;
/// The number of its protocol, the older way.
- (BluetoothL2CAPPSM)getPSM API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Its number here.
@property (readonly, assign) BluetoothL2CAPChannelID localChannelID;
/// Its number here, the older way.
- (BluetoothL2CAPChannelID)getLocalChannelID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Its number at the other device.
@property (readonly, assign) BluetoothL2CAPChannelID remoteChannelID;
/// Its number at the other device, the older way.
- (BluetoothL2CAPChannelID)getRemoteChannelID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Whether the other device opened it.
- (BOOL)isIncoming;
/// Has a method called when it closes.
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)inSelector;
@end

/// Is told what a channel does.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothL2CAPChannelDelegate
@optional
/// Data has come.
- (void)l2capChannelData:(IOBluetoothL2CAPChannel *)l2capChannel data:(void *)dataPointer length:(size_t)dataLength;
/// It is open, or that failed.
- (void)l2capChannelOpenComplete:(IOBluetoothL2CAPChannel *)l2capChannel status:(IOReturn)error;
/// It has closed.
- (void)l2capChannelClosed:(IOBluetoothL2CAPChannel *)l2capChannel;
/// Its settings have changed.
- (void)l2capChannelReconfigured:(IOBluetoothL2CAPChannel *)l2capChannel;
/// Data was sent, or that failed.
- (void)l2capChannelWriteComplete:(IOBluetoothL2CAPChannel *)l2capChannel refcon:(void *)refcon status:(IOReturn)error;
/// More can be sent.
- (void)l2capChannelQueueSpaceAvailable:(IOBluetoothL2CAPChannel *)l2capChannel;
@end

/// Sent when there is a new channel.
extern NSString *const IOBluetoothL2CAPChannelPublishedNotification;
/// Sent when a channel is gone.
extern NSString *const IOBluetoothL2CAPChannelTerminatedNotification;

/// Older ways.
API_UNAVAILABLE(ios, tvos, watchos)
@interface NSObject(IOBluetoothL2CAPChannelDeprecated)
/// Has a function called when data has come.
- (IOReturn)registerIncomingDataListener:(IOBluetoothL2CAPChannelIncomingDataListener)listener refCon:(void *)refCon API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Sends data, and waits.
- (IOReturn)write:(void *)data length:(UInt16)length API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// The channel of a reference for C.
+ (IOBluetoothL2CAPChannel *)withL2CAPChannelRef:(IOBluetoothL2CAPChannelRef)l2capChannelRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// A reference for C.
- (IOBluetoothL2CAPChannelRef)getL2CAPChannelRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@end

#ifdef __cplusplus
}
#endif

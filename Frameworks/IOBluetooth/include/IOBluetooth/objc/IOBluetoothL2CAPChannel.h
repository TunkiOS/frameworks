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

enum IOBluetoothL2CAPChannelEventType {
    kIOBluetoothL2CAPChannelEventTypeData = 1,
    kIOBluetoothL2CAPChannelEventTypeOpenComplete = 2,
    kIOBluetoothL2CAPChannelEventTypeClosed = 3,
    kIOBluetoothL2CAPChannelEventTypeReconfigured = 4,
    kIOBluetoothL2CAPChannelEventTypeWriteComplete = 5,
    kIOBluetoothL2CAPChannelEventTypeQueueSpaceAvailable = 6
};
typedef enum IOBluetoothL2CAPChannelEventType IOBluetoothL2CAPChannelEventType;

struct IOBluetoothL2CAPChannelDataBlock {
    void *dataPtr;
    size_t dataSize;
};
typedef struct IOBluetoothL2CAPChannelDataBlock IOBluetoothL2CAPChannelDataBlock;

struct IOBluetoothL2CAPChannelEvent {
    IOBluetoothL2CAPChannelEventType eventType;
    union {
        IOBluetoothL2CAPChannelDataBlock data;
        void *writeRefCon;
        UInt8 padding[32];
    } u;
    IOReturn status;
};
typedef struct IOBluetoothL2CAPChannelEvent IOBluetoothL2CAPChannelEvent;
typedef void (*IOBluetoothL2CAPChannelIncomingDataListener)(IOBluetoothL2CAPChannelRef, void *, UInt16, void *);
typedef void (*IOBluetoothL2CAPChannelIncomingEventListener)(IOBluetoothL2CAPChannelRef, void *, IOBluetoothL2CAPChannelEvent *);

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
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector;
+ (IOBluetoothUserNotification *)registerForChannelOpenNotifications:(id)object selector:(SEL)selector withPSM:(BluetoothL2CAPPSM)psm direction:(IOBluetoothUserNotificationChannelDirection)inDirection;
+ (instancetype)withObjectID:(IOBluetoothObjectID)objectID;
- (IOReturn)closeChannel;
@property (readonly) BluetoothL2CAPMTU outgoingMTU;
- (BluetoothL2CAPMTU)getOutgoingMTU API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly) BluetoothL2CAPMTU incomingMTU;
- (BluetoothL2CAPMTU)getIncomingMTU API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (IOReturn)requestRemoteMTU:(BluetoothL2CAPMTU)remoteMTU;
- (IOReturn)writeAsyncTrap:(void *)data length:(UInt16)length refcon:(void *)refcon;
- (IOReturn)writeAsync:(void *)data length:(UInt16)length refcon:(void *)refcon;
- (IOReturn)writeSync:(void *)data length:(UInt16)length;
- (IOReturn)setDelegate:(id)channelDelegate;
- (IOReturn)setDelegate:(id)channelDelegate withConfiguration:(NSDictionary *)channelConfiguration;
- (id)delegate;
@property (readonly, retain) IOBluetoothDevice *device;
- (IOBluetoothDevice *)getDevice API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly, assign) IOBluetoothObjectID objectID;
- (IOBluetoothObjectID)getObjectID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly, assign) BluetoothL2CAPPSM PSM;
- (BluetoothL2CAPPSM)getPSM API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly, assign) BluetoothL2CAPChannelID localChannelID;
- (BluetoothL2CAPChannelID)getLocalChannelID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly, assign) BluetoothL2CAPChannelID remoteChannelID;
- (BluetoothL2CAPChannelID)getRemoteChannelID API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (BOOL)isIncoming;
- (IOBluetoothUserNotification *)registerForChannelCloseNotification:(id)observer selector:(SEL)inSelector;
@end

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothL2CAPChannelDelegate
@optional
- (void)l2capChannelData:(IOBluetoothL2CAPChannel *)l2capChannel data:(void *)dataPointer length:(size_t)dataLength;
- (void)l2capChannelOpenComplete:(IOBluetoothL2CAPChannel *)l2capChannel status:(IOReturn)error;
- (void)l2capChannelClosed:(IOBluetoothL2CAPChannel *)l2capChannel;
- (void)l2capChannelReconfigured:(IOBluetoothL2CAPChannel *)l2capChannel;
- (void)l2capChannelWriteComplete:(IOBluetoothL2CAPChannel *)l2capChannel refcon:(void *)refcon status:(IOReturn)error;
- (void)l2capChannelQueueSpaceAvailable:(IOBluetoothL2CAPChannel *)l2capChannel;
@end

extern NSString *const IOBluetoothL2CAPChannelPublishedNotification;
extern NSString *const IOBluetoothL2CAPChannelTerminatedNotification;

API_UNAVAILABLE(ios, tvos, watchos)
@interface NSObject(IOBluetoothL2CAPChannelDeprecated)
- (IOReturn)registerIncomingDataListener:(IOBluetoothL2CAPChannelIncomingDataListener)listener refCon:(void *)refCon API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
- (IOReturn)write:(void *)data length:(UInt16)length API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
+ (IOBluetoothL2CAPChannel *)withL2CAPChannelRef:(IOBluetoothL2CAPChannelRef)l2capChannelRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (IOBluetoothL2CAPChannelRef)getL2CAPChannelRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@end

#ifdef __cplusplus
}
#endif

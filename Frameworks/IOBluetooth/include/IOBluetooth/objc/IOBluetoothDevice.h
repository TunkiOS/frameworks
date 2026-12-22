#pragma once
#include <os/availability.h>
#import <IOKit/IOKitLib.h>
#import <IOBluetooth/Bluetooth.h>
#import <IOBluetooth/IOBluetoothUserLib.h>
#import <IOBluetooth/objc/IOBluetoothObject.h>
#import <IOBluetooth/objc/IOBluetoothUserNotification.h>

#define kIOBluetoothDeviceNotificationNameConnected @"IOBluetoothDeviceConnected"
#define kIOBluetoothDeviceNotificationNameDisconnected @"IOBluetoothDeviceDisconnected"
#define kIOBluetoothDeviceNameChangedNotification @"IOBluetoothDeviceNameChanged"
#define kIOBluetoothDeviceInquiryInfoChangedNotification @"IOBluetoothDeviceInquiryInfoChanged"
#define kIOBluetoothDeviceServicesChangedNotification @"IOBluetoothDeviceServicesChanged"
#define kIOBluetoothL2CAPChannelMaxAllowedIncomingMTU @"MaxAllowedIncomingMTU"
#define kIOBluetoothL2CAPChannelDesiredOutgoingMTU @"DesiredOutgoingMTU"

@class IOBluetoothDevice;
@class IOBluetoothL2CAPChannel;
@class IOBluetoothRFCOMMConnection;
@class IOBluetoothRFCOMMChannel;
@class IOBluetoothSDPServiceRecord;
@class IOBluetoothSDPUUID;

#ifdef __cplusplus
extern "C" {
#endif

/// Is told when a request is done.
API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothDeviceAsyncCallbacks
/// The name is known, or isn't.
- (void)remoteNameRequestComplete:(IOBluetoothDevice *)device status:(IOReturn)status;
/// The device is connected, or isn't.
- (void)connectionComplete:(IOBluetoothDevice *)device status:(IOReturn)status;
/// The services are known, or aren't.
- (void)sdpQueryComplete:(IOBluetoothDevice *)device status:(IOReturn)status;
@end

/// Another device.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothDevice : IOBluetoothObject <NSCoding, NSSecureCoding> {
@protected
    id mServerDevice;
    io_iterator_t mDeviceConnectNotification;
    BluetoothDeviceAddress mAddress;
    NSString *mName;
    NSDate *mLastNameUpdate;
    BluetoothClassOfDevice mClassOfDevice;
    BluetoothPageScanRepetitionMode mPageScanRepetitionMode;
    BluetoothHCIPageScanPeriodMode mPageScanPeriodMode;
    BluetoothHCIPageScanMode mPageScanMode;
    BluetoothClockOffset mClockOffset;
    NSDate *mLastInquiryUpdate;
    BluetoothConnectionHandle mConnectionHandle;
    BluetoothLinkType mLinkType;
    BluetoothHCIEncryptionMode mEncryptionMode;
    NSArray *mServiceArray;
    NSDate *mLastServicesUpdate;
    IOBluetoothRFCOMMConnection *mRFCOMMConnection;
    id _mReserved;
}
/// Has a method called when any device connects.
+ (IOBluetoothUserNotification *)registerForConnectNotifications:(id)observer selector:(SEL)inSelector;
/// Has a method called when it leaves.
- (IOBluetoothUserNotification *)registerForDisconnectNotification:(id)observer selector:(SEL)inSelector;
/// The device with an address.
+ (instancetype)deviceWithAddress:(const BluetoothDeviceAddress *)address;
/// The device with an address, the older way.
+ (instancetype)withAddress:(const BluetoothDeviceAddress *)address API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// The device with an address as text.
+ (instancetype)deviceWithAddressString:(NSString *)address;
/// The device of a reference for C.
+ (instancetype)withDeviceRef:(IOBluetoothDeviceRef)deviceRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// A reference for C.
- (IOBluetoothDeviceRef)getDeviceRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Opens a channel, and waits.
- (IOReturn)openL2CAPChannelSync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm delegate:(id)channelDelegate;
/// Opens a channel, and tells the delegate later.
- (IOReturn)openL2CAPChannelAsync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm delegate:(id)channelDelegate;
/// Opens a channel, or takes one that is open, the older way.
- (IOReturn)openL2CAPChannel:(BluetoothL2CAPPSM)psm findExisting:(BOOL)findExisting newChannel:(IOBluetoothL2CAPChannel * *)newChannel API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Sends data that it has to send back.
- (IOReturn)sendL2CAPEchoRequest:(void *)data length:(UInt16)length;
/// Opens a serial channel, the older way.
- (IOReturn)openRFCOMMChannel:(BluetoothRFCOMMChannelID)channelID channel:(IOBluetoothRFCOMMChannel * *)rfcommChannel API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
/// Opens a serial channel, and waits.
- (IOReturn)openRFCOMMChannelSync:(IOBluetoothRFCOMMChannel * *)rfcommChannel withChannelID:(BluetoothRFCOMMChannelID)channelID delegate:(id)channelDelegate;
/// Opens a serial channel, and tells the delegate later.
- (IOReturn)openRFCOMMChannelAsync:(IOBluetoothRFCOMMChannel * *)rfcommChannel withChannelID:(BluetoothRFCOMMChannelID)channelID delegate:(id)channelDelegate;
/// What kind of device it is.
@property (readonly, nonatomic) BluetoothClassOfDevice classOfDevice;
/// What kind of device it is, the older way.
- (BluetoothClassOfDevice)getClassOfDevice API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// The kinds of services it has.
@property (readonly) BluetoothServiceClassMajor serviceClassMajor;
/// The kinds of services it has, the older way.
- (BluetoothServiceClassMajor)getServiceClassMajor API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// What kind of device it is.
@property (readonly) BluetoothDeviceClassMajor deviceClassMajor;
/// What kind of device it is, the older way.
- (BluetoothDeviceClassMajor)getDeviceClassMajor API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Which closer kind of device it is.
@property (readonly) BluetoothDeviceClassMinor deviceClassMinor;
/// Which closer kind of device it is, the older way.
- (BluetoothDeviceClassMinor)getDeviceClassMinor API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Its name, or nil if that isn't known.
@property (readonly, copy) NSString *name;
/// Its name, the older way.
- (NSString *)getName API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// Its name, or its address if that isn't known.
@property (readonly) NSString *nameOrAddress;
/// Its name or address, the older way.
- (NSString *)getNameOrAddress API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
/// When its name was last read.
@property (readonly, copy) NSDate *lastNameUpdate;
/// When its name was last read, the older way.
- (NSDate *)getLastNameUpdate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Its address.
- (const BluetoothDeviceAddress *)getAddress;
/// Its address as text.
@property (readonly) NSString *addressString;
/// Its address as text, the older way.
- (NSString *)getAddressString API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// How often it listens for calls.
- (BluetoothPageScanRepetitionMode)getPageScanRepetitionMode;
/// How long it listens after an inquiry.
- (BluetoothPageScanPeriodMode)getPageScanPeriodMode;
/// How it listens for calls.
- (BluetoothPageScanMode)getPageScanMode;
/// How far its clock is from this one's.
- (BluetoothClockOffset)getClockOffset;
/// When it was last found.
- (NSDate *)getLastInquiryUpdate;
/// How strong the signal is, from the best on down.
- (BluetoothHCIRSSIValue)RSSI API_AVAILABLE(macos(10.7));
/// How strong the signal is, in decibels.
- (BluetoothHCIRSSIValue)rawRSSI API_AVAILABLE(macos(10.7));
/// Whether it is connected.
- (BOOL)isConnected;
/// Connects, and waits.
- (IOReturn)openConnection;
/// Connects, and tells a target later.
- (IOReturn)openConnection:(id)target;
/// Connects, with a longest time and with a key if need be.
- (IOReturn)openConnection:(id)target withPageTimeout:(BluetoothHCIPageTimeout)pageTimeoutValue authenticationRequired:(BOOL)authenticationRequired;
/// Leaves it.
- (IOReturn)closeConnection;
/// Reads its name, and tells a target later.
- (IOReturn)remoteNameRequest:(id)target;
/// Reads its name, with a longest time.
- (IOReturn)remoteNameRequest:(id)target withPageTimeout:(BluetoothHCIPageTimeout)pageTimeoutValue;
/// Checks its key.
- (IOReturn)requestAuthentication;
/// The connection.
@property (readonly, assign) BluetoothConnectionHandle connectionHandle;
/// The connection, the older way.
- (BluetoothConnectionHandle)getConnectionHandle API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// Whether the other device opened it.
- (BOOL)isIncoming;
/// What kind of connection it is.
- (BluetoothLinkType)getLinkType;
/// What is encrypted.
- (BluetoothHCIEncryptionMode)getEncryptionMode;
/// Asks for its services, and tells a target later.
- (IOReturn)performSDPQuery:(id)target;
/// Asks for some of its services.
- (IOReturn)performSDPQuery:(id)target uuids:(NSArray *)uuidArray API_AVAILABLE(macos(10.7));
/// Its services, or nil if they aren't known.
@property (readonly) NSArray *services;
/// Its services, the older way.
- (NSArray *)getServices API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
/// When its services were last read.
- (NSDate *)getLastServicesUpdate;
/// Its service with an identifier, or nil.
- (IOBluetoothSDPServiceRecord *)getServiceRecordForUUID:(IOBluetoothSDPUUID *)sdpUUID;
/// The devices the user likes.
+ (NSArray *)favoriteDevices;
/// Whether the user likes it.
- (BOOL)isFavorite;
/// Remembers that the user likes it.
- (IOReturn)addToFavorites;
/// Forgets that the user likes it.
- (IOReturn)removeFromFavorites;
/// The devices that were used last, or all for 0.
+ (NSArray *)recentDevices:(unsigned long)numDevices;
/// When it was last used.
- (NSDate *)recentAccessDate;
/// The devices that have a key.
+ (NSArray *)pairedDevices;
/// Whether it has a key.
- (BOOL)isPaired;
/// After what silence the connection is lost.
- (IOReturn)setSupervisionTimeout:(UInt16)timeout;
/// Opens a channel with settings, and waits.
- (IOReturn)openL2CAPChannelSync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm withConfiguration:(NSDictionary *)channelConfiguration delegate:(id)channelDelegate;
/// Opens a channel with settings, and tells the delegate later.
- (IOReturn)openL2CAPChannelAsync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm withConfiguration:(NSDictionary *)channelConfiguration delegate:(id)channelDelegate;
/// The one object for the device, after it was read.
- (id)awakeAfterUsingCoder:(NSCoder *)coder;
@end

#ifdef __cplusplus
}
#endif

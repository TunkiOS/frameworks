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

API_UNAVAILABLE(ios, tvos, watchos)
@protocol IOBluetoothDeviceAsyncCallbacks
- (void)remoteNameRequestComplete:(IOBluetoothDevice *)device status:(IOReturn)status;
- (void)connectionComplete:(IOBluetoothDevice *)device status:(IOReturn)status;
- (void)sdpQueryComplete:(IOBluetoothDevice *)device status:(IOReturn)status;
@end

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
+ (IOBluetoothUserNotification *)registerForConnectNotifications:(id)observer selector:(SEL)inSelector;
- (IOBluetoothUserNotification *)registerForDisconnectNotification:(id)observer selector:(SEL)inSelector;
+ (instancetype)deviceWithAddress:(const BluetoothDeviceAddress *)address;
+ (instancetype)withAddress:(const BluetoothDeviceAddress *)address API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
+ (instancetype)deviceWithAddressString:(NSString *)address;
+ (instancetype)withDeviceRef:(IOBluetoothDeviceRef)deviceRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (IOBluetoothDeviceRef)getDeviceRef API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (IOReturn)openL2CAPChannelSync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm delegate:(id)channelDelegate;
- (IOReturn)openL2CAPChannelAsync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm delegate:(id)channelDelegate;
- (IOReturn)openL2CAPChannel:(BluetoothL2CAPPSM)psm findExisting:(BOOL)findExisting newChannel:(IOBluetoothL2CAPChannel * *)newChannel API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
- (IOReturn)sendL2CAPEchoRequest:(void *)data length:(UInt16)length;
- (IOReturn)openRFCOMMChannel:(BluetoothRFCOMMChannelID)channelID channel:(IOBluetoothRFCOMMChannel * *)rfcommChannel API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
- (IOReturn)openRFCOMMChannelSync:(IOBluetoothRFCOMMChannel * *)rfcommChannel withChannelID:(BluetoothRFCOMMChannelID)channelID delegate:(id)channelDelegate;
- (IOReturn)openRFCOMMChannelAsync:(IOBluetoothRFCOMMChannel * *)rfcommChannel withChannelID:(BluetoothRFCOMMChannelID)channelID delegate:(id)channelDelegate;
@property (readonly, nonatomic) BluetoothClassOfDevice classOfDevice;
- (BluetoothClassOfDevice)getClassOfDevice API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly) BluetoothServiceClassMajor serviceClassMajor;
- (BluetoothServiceClassMajor)getServiceClassMajor API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly) BluetoothDeviceClassMajor deviceClassMajor;
- (BluetoothDeviceClassMajor)getDeviceClassMajor API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly) BluetoothDeviceClassMinor deviceClassMinor;
- (BluetoothDeviceClassMinor)getDeviceClassMinor API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
@property (readonly, copy) NSString *name;
- (NSString *)getName API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
@property (readonly) NSString *nameOrAddress;
- (NSString *)getNameOrAddress API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
@property (readonly, copy) NSDate *lastNameUpdate;
- (NSDate *)getLastNameUpdate API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (const BluetoothDeviceAddress *)getAddress;
@property (readonly) NSString *addressString;
- (NSString *)getAddressString API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (BluetoothPageScanRepetitionMode)getPageScanRepetitionMode;
- (BluetoothPageScanPeriodMode)getPageScanPeriodMode;
- (BluetoothPageScanMode)getPageScanMode;
- (BluetoothClockOffset)getClockOffset;
- (NSDate *)getLastInquiryUpdate;
- (BluetoothHCIRSSIValue)RSSI API_AVAILABLE(macos(10.7));
- (BluetoothHCIRSSIValue)rawRSSI API_AVAILABLE(macos(10.7));
- (BOOL)isConnected;
- (IOReturn)openConnection;
- (IOReturn)openConnection:(id)target;
- (IOReturn)openConnection:(id)target withPageTimeout:(BluetoothHCIPageTimeout)pageTimeoutValue authenticationRequired:(BOOL)authenticationRequired;
- (IOReturn)closeConnection;
- (IOReturn)remoteNameRequest:(id)target;
- (IOReturn)remoteNameRequest:(id)target withPageTimeout:(BluetoothHCIPageTimeout)pageTimeoutValue;
- (IOReturn)requestAuthentication;
@property (readonly, assign) BluetoothConnectionHandle connectionHandle;
- (BluetoothConnectionHandle)getConnectionHandle API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (BOOL)isIncoming;
- (BluetoothLinkType)getLinkType;
- (BluetoothHCIEncryptionMode)getEncryptionMode;
- (IOReturn)performSDPQuery:(id)target;
- (IOReturn)performSDPQuery:(id)target uuids:(NSArray *)uuidArray API_AVAILABLE(macos(10.7));
@property (readonly) NSArray *services;
- (NSArray *)getServices API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
- (NSDate *)getLastServicesUpdate;
- (IOBluetoothSDPServiceRecord *)getServiceRecordForUUID:(IOBluetoothSDPUUID *)sdpUUID;
+ (NSArray *)favoriteDevices;
- (BOOL)isFavorite;
- (IOReturn)addToFavorites;
- (IOReturn)removeFromFavorites;
+ (NSArray *)recentDevices:(unsigned long)numDevices;
- (NSDate *)recentAccessDate;
+ (NSArray *)pairedDevices;
- (BOOL)isPaired;
- (IOReturn)setSupervisionTimeout:(UInt16)timeout;
- (IOReturn)openL2CAPChannelSync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm withConfiguration:(NSDictionary *)channelConfiguration delegate:(id)channelDelegate;
- (IOReturn)openL2CAPChannelAsync:(IOBluetoothL2CAPChannel * *)newChannel withPSM:(BluetoothL2CAPPSM)psm withConfiguration:(NSDictionary *)channelConfiguration delegate:(id)channelDelegate;
- (id)awakeAfterUsingCoder:(NSCoder *)coder;
@end

#ifdef __cplusplus
}
#endif

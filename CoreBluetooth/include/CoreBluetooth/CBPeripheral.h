#import <CoreBluetooth/CBPeer.h>
#import <CoreBluetooth/CBL2CAPChannel.h>
#import <CoreBluetooth/CBDefines.h>

@class CBCharacteristic, CBDescriptor, CBService, CBUUID, CBPeripheral;

NS_ASSUME_NONNULL_BEGIN

/** How a write to a characteristic is carried out. */
typedef NS_ENUM(NSInteger, CBCharacteristicWriteType) {
    /** The peripheral confirms the write, and the delegate hears the result. */
    CBCharacteristicWriteWithResponse = 0,
    /** The write is sent and no confirmation comes back. */
    CBCharacteristicWriteWithoutResponse,
};

/** The state of a connection to a peripheral. */
typedef NS_ENUM(NSInteger, CBPeripheralState) {
    /** Not connected. */
    CBPeripheralStateDisconnected = 0,
    /** A connection is being made. */
    CBPeripheralStateConnecting,
    /** Connected. */
    CBPeripheralStateConnected,
    /** A disconnection is under way. */
    CBPeripheralStateDisconnecting,
};

/** The part a device plays in a channel sounding session. */
typedef NS_ENUM(NSInteger, CBChannelSoundingSessionConfigurationRole) {
    /** The device starts the measurement. */
    CBChannelSoundingSessionConfigurationRoleInitiator = 0
} NS_SWIFT_NAME(CBChannelSoundingSessionConfiguration.Role);

/** The settings of a channel sounding session. */
CB_EXTERN_CLASS
@interface CBChannelSoundingSessionConfiguration : NSObject

/** The role the local device takes. */
@property (nonatomic, readonly) CBChannelSoundingSessionConfigurationRole role;

/** Makes a configuration for a role. */
- (instancetype)initWithRole:(CBChannelSoundingSessionConfigurationRole)role NS_DESIGNATED_INITIALIZER;

@end

/** The outcome of one channel sounding procedure. */
CB_EXTERN_CLASS
@interface CBChannelSoundingProcedureResults : NSObject

- (instancetype)init NS_UNAVAILABLE;

/** The measured distance to the peer, in meters. */
@property (nonatomic, readonly) double distance;

@end

@protocol CBPeripheralDelegate;

/** A remote peripheral, seen by a central manager. */
@interface CBPeripheral : CBPeer

/** Receives the results of requests to the peripheral. */
@property (weak, nonatomic, nullable) id<CBPeripheralDelegate> delegate;

/** The peripheral's name, if known. */
@property (retain, readonly, nullable) NSString *name;

/** The signal strength read last, in dBm. */
@property (retain, readonly, nullable) NSNumber *RSSI;

/** The state of the connection. */
@property (readonly) CBPeripheralState state;

/** The services found by discovery, or nil before any. */
@property (retain, readonly, nullable) NSArray<CBService *> *services;

/** Whether a write without response can be sent now. */
@property (readonly) BOOL canSendWriteWithoutResponse;

/** Whether the peripheral may use the Apple Notification Center Service of this device. */
@property (readonly) BOOL ancsAuthorized;

/** Asks for the signal strength of the connection; the delegate hears the answer. */
- (void)readRSSI;

/** Discovers the peripheral's services, or only those with the given UUIDs. */
- (void)discoverServices:(nullable NSArray<CBUUID *> *)serviceUUIDs;

/** Discovers the services a service includes. */
- (void)discoverIncludedServices:(nullable NSArray<CBUUID *> *)includedServiceUUIDs forService:(CBService *)service;

/** Discovers a service's characteristics, or only those with the given UUIDs. */
- (void)discoverCharacteristics:(nullable NSArray<CBUUID *> *)characteristicUUIDs forService:(CBService *)service;

/** Reads a characteristic's value; the delegate hears it. */
- (void)readValueForCharacteristic:(CBCharacteristic *)characteristic;

/** The most bytes one write of the given type carries. */
- (NSUInteger)maximumWriteValueLengthForType:(CBCharacteristicWriteType)type;

/** Writes a characteristic's value. */
- (void)writeValue:(NSData *)data forCharacteristic:(CBCharacteristic *)characteristic type:(CBCharacteristicWriteType)type;

/** Switches notifications or indications of a characteristic on or off. */
- (void)setNotifyValue:(BOOL)enabled forCharacteristic:(CBCharacteristic *)characteristic;

/** Discovers a characteristic's descriptors. */
- (void)discoverDescriptorsForCharacteristic:(CBCharacteristic *)characteristic;

/** Reads a descriptor's value. */
- (void)readValueForDescriptor:(CBDescriptor *)descriptor;

/** Writes a descriptor's value. */
- (void)writeValue:(NSData *)data forDescriptor:(CBDescriptor *)descriptor;

/** Opens an L2CAP channel on the given PSM. */
- (void)openL2CAPChannel:(CBL2CAPPSM)PSM;

/** Starts measuring the distance to the peripheral; the delegate hears the results. */
- (void)startChannelSoundingSession:(CBChannelSoundingSessionConfiguration *)configuration;

/** Ends the channel sounding session, if one is running. */
- (void)cancelChannelSoundingSession;

@end

/** What a peripheral's delegate hears. Every method is optional. */
@protocol CBPeripheralDelegate <NSObject>
@optional
/** The peripheral's name changed. */
- (void)peripheralDidUpdateName:(CBPeripheral *)peripheral;
/** A signal strength update arrived; superseded by the read-RSSI callback. */
- (void)peripheralDidUpdateRSSI:(CBPeripheral *)peripheral error:(nullable NSError *)error;
/** Services of the peripheral changed; the old ones are invalid. */
- (void)peripheral:(CBPeripheral *)peripheral didModifyServices:(NSArray<CBService *> *)invalidatedServices;
/** A signal strength read finished. */
- (void)peripheral:(CBPeripheral *)peripheral didReadRSSI:(NSNumber *)RSSI error:(nullable NSError *)error;
/** Service discovery finished. */
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverServices:(nullable NSError *)error;
/** Discovery of included services finished. */
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverIncludedServicesForService:(CBService *)service error:(nullable NSError *)error;
/** Characteristic discovery finished. */
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverCharacteristicsForService:(CBService *)service error:(nullable NSError *)error;
/** A read finished or a notification arrived. */
- (void)peripheral:(CBPeripheral *)peripheral didUpdateValueForCharacteristic:(CBCharacteristic *)characteristic error:(nullable NSError *)error;
/** A write with response finished. */
- (void)peripheral:(CBPeripheral *)peripheral didWriteValueForCharacteristic:(CBCharacteristic *)characteristic error:(nullable NSError *)error;
/** Switching notifications on or off finished. */
- (void)peripheral:(CBPeripheral *)peripheral didUpdateNotificationStateForCharacteristic:(CBCharacteristic *)characteristic error:(nullable NSError *)error;
/** Descriptor discovery finished. */
- (void)peripheral:(CBPeripheral *)peripheral didDiscoverDescriptorsForCharacteristic:(CBCharacteristic *)characteristic error:(nullable NSError *)error;
/** A descriptor read finished. */
- (void)peripheral:(CBPeripheral *)peripheral didUpdateValueForDescriptor:(CBDescriptor *)descriptor error:(nullable NSError *)error;
/** A descriptor write finished. */
- (void)peripheral:(CBPeripheral *)peripheral didWriteValueForDescriptor:(CBDescriptor *)descriptor error:(nullable NSError *)error;
/** The link can take writes without response again after being full. */
- (void)peripheralIsReadyToSendWriteWithoutResponse:(CBPeripheral *)peripheral;
/** An L2CAP channel was opened, or opening it failed. */
- (void)peripheral:(CBPeripheral *)peripheral didOpenL2CAPChannel:(nullable CBL2CAPChannel *)channel error:(nullable NSError *)error;
/** A channel sounding procedure produced results, or failed. */
- (void)peripheral:(CBPeripheral *)peripheral didReceiveChannelSoundingProcedureResults:(nullable CBChannelSoundingProcedureResults *)results error:(nullable NSError *)error;
/** The channel sounding session ended. */
- (void)peripheral:(CBPeripheral *)peripheral didCompleteChannelSoundingSession:(nullable NSError *)error;
@end

NS_ASSUME_NONNULL_END

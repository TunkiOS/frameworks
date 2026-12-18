#import <CoreBluetooth/CBAttribute.h>
#import <CoreBluetooth/CBCentral.h>

@class CBDescriptor, CBService;

NS_ASSUME_NONNULL_BEGIN

/** What a characteristic allows, as GATT's property bits. */
typedef NS_OPTIONS(NSUInteger, CBCharacteristicProperties) {
    /** The value may be included in advertising. */
    CBCharacteristicPropertyBroadcast = 0x01,
    /** The value may be read. */
    CBCharacteristicPropertyRead = 0x02,
    /** The value may be written without a response. */
    CBCharacteristicPropertyWriteWithoutResponse = 0x04,
    /** The value may be written, with a response. */
    CBCharacteristicPropertyWrite = 0x08,
    /** The server may send notifications of the value. */
    CBCharacteristicPropertyNotify = 0x10,
    /** The server may send indications of the value. */
    CBCharacteristicPropertyIndicate = 0x20,
    /** The value may be written with a signed write. */
    CBCharacteristicPropertyAuthenticatedSignedWrites = 0x40,
    /** More properties are in the extended properties descriptor. */
    CBCharacteristicPropertyExtendedProperties = 0x80,
    /** Notifications need an encrypted link. */
    CBCharacteristicPropertyNotifyEncryptionRequired = 0x100,
    /** Indications need an encrypted link. */
    CBCharacteristicPropertyIndicateEncryptionRequired = 0x200,
};

/** A characteristic of a remote service. */
@interface CBCharacteristic : CBAttribute

/** The service the characteristic belongs to. */
@property (readonly, nullable, nonatomic) CBService *service;

/** What the characteristic allows. */
@property (readonly, nonatomic) CBCharacteristicProperties properties;

/** The last value read or notified, if any. */
@property (retain, readonly, nullable) NSData *value;

/** The characteristic's descriptors, once discovered. */
@property (retain, readonly, nullable) NSArray<CBDescriptor *> *descriptors;

/** Whether the value is being broadcast in advertising. */
@property (readonly) BOOL isBroadcasted;

/** Whether notifications or indications of the value are switched on. */
@property (readonly) BOOL isNotifying;

@end

/** What a published attribute allows a remote device to do. */
typedef NS_OPTIONS(NSUInteger, CBAttributePermissions) {
    /** Remote devices may read the value. */
    CBAttributePermissionsReadable = 0x01,
    /** Remote devices may write the value. */
    CBAttributePermissionsWriteable = 0x02,
    /** Reads need an encrypted link. */
    CBAttributePermissionsReadEncryptionRequired = 0x04,
    /** Writes need an encrypted link. */
    CBAttributePermissionsWriteEncryptionRequired = 0x08,
};

/** A characteristic that a peripheral manager publishes. */
@interface CBMutableCharacteristic : CBCharacteristic

/** The service the characteristic is part of, set when it is added to one. */
@property (readwrite, nullable, nonatomic) CBService *service;

/** What the characteristic allows. */
@property (assign, readwrite, nonatomic) CBCharacteristicProperties properties;

/** A fixed value served for reads, or nil if reads are answered by the delegate. */
@property (retain, readwrite, nullable) NSData *value;

/** The characteristic's descriptors. */
@property (retain, readwrite, nullable) NSArray<CBDescriptor *> *descriptors;

/** What remote devices may do with the value. */
@property (assign, readwrite, nonatomic) CBAttributePermissions permissions;

/** The centrals subscribed to the value's updates. */
@property (retain, readonly, nullable) NSArray<CBCentral *> *subscribedCentrals;

/** Makes a characteristic. A fixed `value` must go with read-only properties and permissions. */
- (instancetype)initWithType:(CBUUID *)UUID properties:(CBCharacteristicProperties)properties value:(nullable NSData *)value permissions:(CBAttributePermissions)permissions;

@end

NS_ASSUME_NONNULL_END

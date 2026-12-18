#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** A Bluetooth UUID in its 16-bit, 32-bit or 128-bit form. */
@interface CBUUID : NSObject <NSCopying>

/** The UUID's bytes, two, four or sixteen of them, most significant first. */
@property (nonatomic, readonly, copy) NSData *data;

/** The UUID as text: the short form for 16 and 32-bit UUIDs, the dashed form for 128-bit ones. */
@property (nonatomic, readonly) NSString *UUIDString;

/** Makes a UUID from text of four, eight or 36 characters. Raises an exception for anything else. */
+ (CBUUID *)UUIDWithString:(NSString *)theString NS_SWIFT_NAME(uuid(string:));

/** Makes a UUID from two, four or sixteen bytes. Raises an exception for any other length. */
+ (CBUUID *)UUIDWithData:(NSData *)theData NS_SWIFT_NAME(uuid(data:));

/** Makes a 128-bit UUID from a system UUID. */
+ (CBUUID *)UUIDWithNSUUID:(NSUUID *)theUUID NS_SWIFT_NAME(uuid(nsuuid:));

/** The 128-bit form of the UUID as a system UUID; a short UUID is widened on the Bluetooth base UUID. */
@property (nonatomic, readonly) NSUUID *UUID;

@end

/** The type UUID of a characteristic's extended properties descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDCharacteristicExtendedPropertiesString;
/** The type UUID of a characteristic's user description descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDCharacteristicUserDescriptionString;
/** The type UUID of a client characteristic configuration descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDClientCharacteristicConfigurationString;
/** The type UUID of a server characteristic configuration descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDServerCharacteristicConfigurationString;
/** The type UUID of a characteristic presentation format descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDCharacteristicFormatString;
/** The type UUID of a characteristic aggregate format descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDCharacteristicAggregateFormatString;
/** The type UUID of a characteristic valid range descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDCharacteristicValidRangeString;
/** The type UUID of a characteristic observation schedule descriptor. */
FOUNDATION_EXPORT NSString *const CBUUIDCharacteristicObservationScheduleString;
/** The type UUID of the characteristic that publishes an L2CAP channel's PSM. */
FOUNDATION_EXPORT NSString *const CBUUIDL2CAPPSMCharacteristicString;

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** Key of the device's local name, an NSString. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataLocalNameKey;
/** Key of the manufacturer-specific data, an NSData. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataManufacturerDataKey;
/** Key of the service data, an NSDictionary from CBUUID to NSData. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataServiceDataKey;
/** Key of the advertised service UUIDs, an NSArray of CBUUID. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataServiceUUIDsKey;
/** Key of the service UUIDs that did not fit in the advertisement, an NSArray of CBUUID. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataOverflowServiceUUIDsKey;
/** Key of the transmit power in dBm, an NSNumber. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataTxPowerLevelKey;
/** Key of whether the device accepts connections, an NSNumber holding a BOOL. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataIsConnectable;
/** Key of the service UUIDs the device asks to be solicited for, an NSArray of CBUUID. */
FOUNDATION_EXPORT NSString *const CBAdvertisementDataSolicitedServiceUUIDsKey;

NS_ASSUME_NONNULL_END

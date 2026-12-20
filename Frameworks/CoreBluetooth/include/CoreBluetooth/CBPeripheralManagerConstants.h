#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** Option of a peripheral manager: an NSNumber BOOL, whether to alert the user when Bluetooth is off. */
FOUNDATION_EXPORT NSString *const CBPeripheralManagerOptionShowPowerAlertKey;
/** Option of a peripheral manager: an NSString naming the manager for state restoration. */
FOUNDATION_EXPORT NSString *const CBPeripheralManagerOptionRestoreIdentifierKey;
/** Restored-state key: the NSArray of CBMutableService the manager had published. */
FOUNDATION_EXPORT NSString *const CBPeripheralManagerRestoredStateServicesKey;
/** Restored-state key: the NSDictionary of advertising data in effect. */
FOUNDATION_EXPORT NSString *const CBPeripheralManagerRestoredStateAdvertisementDataKey;

NS_ASSUME_NONNULL_END

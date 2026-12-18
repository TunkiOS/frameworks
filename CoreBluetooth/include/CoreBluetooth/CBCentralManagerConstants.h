#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** Option of a central manager: an NSNumber BOOL, whether to alert the user when Bluetooth is off. */
FOUNDATION_EXPORT NSString *const CBCentralManagerOptionShowPowerAlertKey;
/** Option of a central manager: an NSString naming the manager for state restoration. */
FOUNDATION_EXPORT NSString *const CBCentralManagerOptionRestoreIdentifierKey;
/** Scan option: an NSNumber BOOL, whether to report every advertisement rather than the first from each device. */
FOUNDATION_EXPORT NSString *const CBCentralManagerScanOptionAllowDuplicatesKey;
/** Scan option: an NSArray of CBUUID the scan solicits. */
FOUNDATION_EXPORT NSString *const CBCentralManagerScanOptionSolicitedServiceUUIDsKey;
/** Connect option: an NSNumber BOOL, whether to alert the user of a connection while suspended. */
FOUNDATION_EXPORT NSString *const CBConnectPeripheralOptionNotifyOnConnectionKey;
/** Connect option: an NSNumber BOOL, whether to alert the user of a disconnection while suspended. */
FOUNDATION_EXPORT NSString *const CBConnectPeripheralOptionNotifyOnDisconnectionKey;
/** Connect option: an NSNumber BOOL, whether to alert the user of a notification while suspended. */
FOUNDATION_EXPORT NSString *const CBConnectPeripheralOptionNotifyOnNotificationKey;
/** Connect option: an NSNumber BOOL, whether the link may bridge classic Bluetooth. */
FOUNDATION_EXPORT NSString *const CBConnectPeripheralOptionEnableTransportBridgingKey;
/** Connect option: an NSNumber BOOL, whether the connection needs the notification center service. */
FOUNDATION_EXPORT NSString *const CBConnectPeripheralOptionRequiresANCS;
/** Connect option: an NSNumber, seconds to wait before connecting. */
FOUNDATION_EXPORT NSString *const CBConnectPeripheralOptionStartDelayKey;
/** Restored-state key: the NSArray of CBPeripheral the manager had. */
FOUNDATION_EXPORT NSString *const CBCentralManagerRestoredStatePeripheralsKey;
/** Restored-state key: the NSArray of CBUUID the manager was scanning for. */
FOUNDATION_EXPORT NSString *const CBCentralManagerRestoredStateScanServicesKey;
/** Restored-state key: the NSDictionary of scan options in effect. */
FOUNDATION_EXPORT NSString *const CBCentralManagerRestoredStateScanOptionsKey;
/** The keys of the options that choose which connection events a manager hears about. */
typedef NSString *CBConnectionEventMatchingOption NS_TYPED_ENUM;

/** Connection-event option: an NSArray of NSUUID naming the peripherals to watch. */
FOUNDATION_EXPORT CBConnectionEventMatchingOption const CBConnectionEventMatchingOptionPeripheralUUIDs;
/** Connection-event option: an NSArray of CBUUID naming the services to watch. */
FOUNDATION_EXPORT CBConnectionEventMatchingOption const CBConnectionEventMatchingOptionServiceUUIDs;

NS_ASSUME_NONNULL_END

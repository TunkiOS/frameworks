#import <CoreBluetooth/CoreBluetooth.h>

/* The framework's string constants. Their values are the names the
 * documentation gives; Swift cannot define a C global of this kind. */

NSErrorDomain const CBErrorDomain = @"CBErrorDomain";
NSErrorDomain const CBATTErrorDomain = @"CBATTErrorDomain";

NSString *const CBUUIDCharacteristicExtendedPropertiesString = @"2900";
NSString *const CBUUIDCharacteristicUserDescriptionString = @"2901";
NSString *const CBUUIDClientCharacteristicConfigurationString = @"2902";
NSString *const CBUUIDServerCharacteristicConfigurationString = @"2903";
NSString *const CBUUIDCharacteristicFormatString = @"2904";
NSString *const CBUUIDCharacteristicAggregateFormatString = @"2905";
NSString *const CBUUIDCharacteristicValidRangeString = @"2906";
NSString *const CBUUIDCharacteristicObservationScheduleString = @"2910";
NSString *const CBUUIDL2CAPPSMCharacteristicString = @"ABDD3056-28FA-441D-A470-55A75A52553A";

NSString *const CBAdvertisementDataLocalNameKey = @"kCBAdvDataLocalName";
NSString *const CBAdvertisementDataManufacturerDataKey = @"kCBAdvDataManufacturerData";
NSString *const CBAdvertisementDataServiceDataKey = @"kCBAdvDataServiceData";
NSString *const CBAdvertisementDataServiceUUIDsKey = @"kCBAdvDataServiceUUIDs";
NSString *const CBAdvertisementDataOverflowServiceUUIDsKey = @"kCBAdvDataOverflowServiceUUIDs";
NSString *const CBAdvertisementDataTxPowerLevelKey = @"kCBAdvDataTxPowerLevel";
NSString *const CBAdvertisementDataIsConnectable = @"kCBAdvDataIsConnectable";
NSString *const CBAdvertisementDataSolicitedServiceUUIDsKey = @"kCBAdvDataSolicitedServiceUUIDs";

NSString *const CBCentralManagerOptionShowPowerAlertKey = @"kCBInitOptionShowPowerAlert";
NSString *const CBCentralManagerOptionRestoreIdentifierKey = @"kCBInitOptionRestoreIdentifier";
NSString *const CBCentralManagerScanOptionAllowDuplicatesKey = @"kCBScanOptionAllowDuplicates";
NSString *const CBCentralManagerScanOptionSolicitedServiceUUIDsKey = @"kCBScanOptionSolicitedServiceUUIDs";
NSString *const CBConnectPeripheralOptionNotifyOnConnectionKey = @"kCBConnectOptionNotifyOnConnection";
NSString *const CBConnectPeripheralOptionNotifyOnDisconnectionKey = @"kCBConnectOptionNotifyOnDisconnection";
NSString *const CBConnectPeripheralOptionNotifyOnNotificationKey = @"kCBConnectOptionNotifyOnNotification";
NSString *const CBConnectPeripheralOptionEnableTransportBridgingKey = @"kCBConnectOptionEnableTransportBridging";
NSString *const CBConnectPeripheralOptionRequiresANCS = @"kCBConnectOptionRequiresANCS";
NSString *const CBConnectPeripheralOptionStartDelayKey = @"kCBConnectOptionStartDelay";
NSString *const CBCentralManagerRestoredStatePeripheralsKey = @"kCBRestoredPeripherals";
NSString *const CBCentralManagerRestoredStateScanServicesKey = @"kCBRestoredScanServices";
NSString *const CBCentralManagerRestoredStateScanOptionsKey = @"kCBRestoredScanOptions";
CBConnectionEventMatchingOption const CBConnectionEventMatchingOptionPeripheralUUIDs = @"kCBConnectionEventMatchingOptionPeripheralUUIDs";
CBConnectionEventMatchingOption const CBConnectionEventMatchingOptionServiceUUIDs = @"kCBConnectionEventMatchingOptionServiceUUIDs";

NSString *const CBPeripheralManagerOptionShowPowerAlertKey = @"kCBInitOptionShowPowerAlert";
NSString *const CBPeripheralManagerOptionRestoreIdentifierKey = @"kCBInitOptionRestoreIdentifier";
NSString *const CBPeripheralManagerRestoredStateServicesKey = @"kCBRestoredServices";
NSString *const CBPeripheralManagerRestoredStateAdvertisementDataKey = @"kCBRestoredAdvertisementData";

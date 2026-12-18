#import <CoreBluetooth/CBManager.h>
#import <CoreBluetooth/CBPeripheral.h>
#import <CoreBluetooth/CBCentralManagerConstants.h>

@class CBUUID;
@protocol CBCentralManagerDelegate;

NS_ASSUME_NONNULL_BEGIN

/** Optional capabilities of a central manager. */
typedef NS_OPTIONS(NSUInteger, CBCentralManagerFeature) {
    /** Scanning and connecting with extended advertising. */
    CBCentralManagerFeatureExtendedScanAndConnect = 1UL << 0,
    /** Distance measurement by channel sounding. */
    CBCentralManagerFeatureChannelSounding = 1UL << 10,
};

/** A change in a peripheral's connection that the app asked to hear about. */
typedef NS_ENUM(NSInteger, CBConnectionEvent) {
    /** The peripheral disconnected. */
    CBConnectionEventPeerDisconnected = 0,
    /** The peripheral connected. */
    CBConnectionEventPeerConnected = 1,
};

/** Scans for, connects to, and manages peripherals as a central. */
@interface CBCentralManager : CBManager

/** Receives the manager's state changes and discoveries. */
@property (weak, nonatomic, nullable) id<CBCentralManagerDelegate> delegate;

/** Whether a scan is running. */
@property (nonatomic, assign, readonly) BOOL isScanning;

/** Makes a manager that calls its delegate on the main queue. */
- (instancetype)init;

/** Makes a manager that calls its delegate on `queue`, or on the main queue when nil. */
- (instancetype)initWithDelegate:(nullable id<CBCentralManagerDelegate>)delegate queue:(nullable dispatch_queue_t)queue;

/** Makes a manager with options (see CBCentralManagerConstants.h). */
- (instancetype)initWithDelegate:(nullable id<CBCentralManagerDelegate>)delegate queue:(nullable dispatch_queue_t)queue options:(nullable NSDictionary<NSString *, id> *)options;

/** Whether this device supports all the given features. */
+ (BOOL)supportsFeatures:(CBCentralManagerFeature)features;

/** The peripherals the manager knows with the given identifiers. */
- (NSArray<CBPeripheral *> *)retrievePeripheralsWithIdentifiers:(NSArray<NSUUID *> *)identifiers;

/** The peripherals connected to the system that offer any of the given services. */
- (NSArray<CBPeripheral *> *)retrieveConnectedPeripheralsWithServices:(NSArray<CBUUID *> *)serviceUUIDs;

/** Starts scanning for peripherals advertising any of the services, or any peripheral when nil. */
- (void)scanForPeripheralsWithServices:(nullable NSArray<CBUUID *> *)serviceUUIDs options:(nullable NSDictionary<NSString *, id> *)options;

/** Stops scanning. */
- (void)stopScan;

/** Connects to a peripheral. The connection stays pending until it succeeds or is cancelled. */
- (void)connectPeripheral:(CBPeripheral *)peripheral options:(nullable NSDictionary<NSString *, id> *)options;

/** Cancels a connection or a connection attempt. */
- (void)cancelPeripheralConnection:(CBPeripheral *)peripheral;

/** Asks to hear when peripherals connect or disconnect. */
- (void)registerForConnectionEventsWithOptions:(nullable NSDictionary<CBConnectionEventMatchingOption, id> *)options;

@end

/** What a central manager's delegate hears. */
@protocol CBCentralManagerDelegate <NSObject>
/** The manager's state changed. */
- (void)centralManagerDidUpdateState:(CBCentralManager *)central;
@optional
/** The system is restoring the manager after the app was relaunched. */
- (void)centralManager:(CBCentralManager *)central willRestoreState:(NSDictionary<NSString *, id> *)dict;
/** A peripheral was found while scanning. */
- (void)centralManager:(CBCentralManager *)central didDiscoverPeripheral:(CBPeripheral *)peripheral advertisementData:(NSDictionary<NSString *, id> *)advertisementData RSSI:(NSNumber *)RSSI;
/** A connection succeeded. */
- (void)centralManager:(CBCentralManager *)central didConnectPeripheral:(CBPeripheral *)peripheral;
/** A connection attempt failed. */
- (void)centralManager:(CBCentralManager *)central didFailToConnectPeripheral:(CBPeripheral *)peripheral error:(nullable NSError *)error;
/** A connection ended; `error` is nil when the app asked for it. */
- (void)centralManager:(CBCentralManager *)central didDisconnectPeripheral:(CBPeripheral *)peripheral error:(nullable NSError *)error;
/** A connection ended, with the time and whether the system is reconnecting. */
- (void)centralManager:(CBCentralManager *)central didDisconnectPeripheral:(CBPeripheral *)peripheral timestamp:(CFAbsoluteTime)timestamp isReconnecting:(BOOL)isReconnecting error:(nullable NSError *)error;
/** A connection event the app registered for occurred. */
- (void)centralManager:(CBCentralManager *)central connectionEventDidOccur:(CBConnectionEvent)event forPeripheral:(CBPeripheral *)peripheral;
/** The peripheral's authorization to use the notification center service changed. */
- (void)centralManager:(CBCentralManager *)central didUpdateANCSAuthorizationForPeripheral:(CBPeripheral *)peripheral;
@end

NS_ASSUME_NONNULL_END

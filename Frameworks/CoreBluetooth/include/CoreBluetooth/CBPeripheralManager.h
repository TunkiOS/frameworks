#import <CoreBluetooth/CBManager.h>
#import <CoreBluetooth/CBAdvertisementData.h>
#import <CoreBluetooth/CBATTRequest.h>
#import <CoreBluetooth/CBCentral.h>
#import <CoreBluetooth/CBCharacteristic.h>
#import <CoreBluetooth/CBL2CAPChannel.h>
#import <CoreBluetooth/CBService.h>

@protocol CBPeripheralManagerDelegate;

NS_ASSUME_NONNULL_BEGIN

/** The app's authorization to advertise, in its older form. */
typedef NS_ENUM(NSInteger, CBPeripheralManagerAuthorizationStatus) {
    /** The user has not been asked. */
    CBPeripheralManagerAuthorizationStatusNotDetermined = 0,
    /** Use is restricted by the system. */
    CBPeripheralManagerAuthorizationStatusRestricted,
    /** The user refused. */
    CBPeripheralManagerAuthorizationStatusDenied,
    /** The app may advertise. */
    CBPeripheralManagerAuthorizationStatusAuthorized,
};

/** How often a connected central should exchange data. */
typedef NS_ENUM(NSInteger, CBPeripheralManagerConnectionLatency) {
    /** Long intervals, saving power. */
    CBPeripheralManagerConnectionLatencyLow = 0,
    /** Intervals between low and high. */
    CBPeripheralManagerConnectionLatencyMedium,
    /** Short intervals, for throughput. */
    CBPeripheralManagerConnectionLatencyHigh
};

/** Publishes services and advertises as a peripheral. */
@interface CBPeripheralManager : CBManager

/** Receives the manager's state changes and the requests of centrals. */
@property (weak, nonatomic, nullable) id<CBPeripheralManagerDelegate> delegate;

/** Whether the manager is advertising. */
@property (nonatomic, readonly) BOOL isAdvertising;

/** The authorization to advertise, before any manager exists. */
+ (CBPeripheralManagerAuthorizationStatus)authorizationStatus;

/** Makes a manager that calls its delegate on the main queue. */
- (instancetype)init;

/** Makes a manager that calls its delegate on `queue`, or on the main queue when nil. */
- (instancetype)initWithDelegate:(nullable id<CBPeripheralManagerDelegate>)delegate queue:(nullable dispatch_queue_t)queue;

/** Makes a manager with options (see CBPeripheralManagerConstants.h). */
- (instancetype)initWithDelegate:(nullable id<CBPeripheralManagerDelegate>)delegate queue:(nullable dispatch_queue_t)queue options:(nullable NSDictionary<NSString *, id> *)options;

/** Starts advertising with the given data (see CBAdvertisementData.h). */
- (void)startAdvertising:(nullable NSDictionary<NSString *, id> *)advertisementData;

/** Stops advertising. */
- (void)stopAdvertising;

/** Asks for a connection interval for a central. */
- (void)setDesiredConnectionLatency:(CBPeripheralManagerConnectionLatency)latency forCentral:(CBCentral *)central;

/** Publishes a service and its characteristics. */
- (void)addService:(CBMutableService *)service;

/** Withdraws a published service. */
- (void)removeService:(CBMutableService *)service;

/** Withdraws every published service. */
- (void)removeAllServices;

/** Answers a read or write request with an ATT result. */
- (void)respondToRequest:(CBATTRequest *)request withResult:(CBATTError)result;

/** Sends a new value to subscribed centrals; returns NO when the queue is full and the delegate will say when to retry. */
- (BOOL)updateValue:(NSData *)value forCharacteristic:(CBMutableCharacteristic *)characteristic onSubscribedCentrals:(nullable NSArray<CBCentral *> *)centrals;

/** Publishes an L2CAP channel; the delegate learns its PSM. */
- (void)publishL2CAPChannelWithEncryption:(BOOL)encryptionRequired;

/** Withdraws a published L2CAP channel. */
- (void)unpublishL2CAPChannel:(CBL2CAPPSM)PSM;

@end

/** What a peripheral manager's delegate hears. */
@protocol CBPeripheralManagerDelegate <NSObject>
/** The manager's state changed. */
- (void)peripheralManagerDidUpdateState:(CBPeripheralManager *)peripheral;
@optional
/** The system is restoring the manager after the app was relaunched. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral willRestoreState:(NSDictionary<NSString *, id> *)dict;
/** Publishing a service finished. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral didAddService:(CBService *)service error:(nullable NSError *)error;
/** Advertising started, or failed to. */
- (void)peripheralManagerDidStartAdvertising:(CBPeripheralManager *)peripheral error:(nullable NSError *)error;
/** A central subscribed to a characteristic. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral central:(CBCentral *)central didSubscribeToCharacteristic:(CBCharacteristic *)characteristic;
/** A central unsubscribed from a characteristic. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral central:(CBCentral *)central didUnsubscribeFromCharacteristic:(CBCharacteristic *)characteristic;
/** The queue of updates has room again after `updateValue` returned NO. */
- (void)peripheralManagerIsReadyToUpdateSubscribers:(CBPeripheralManager *)peripheral;
/** A central asked to read a characteristic. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral didReceiveReadRequest:(CBATTRequest *)request;
/** A central wrote characteristics. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral didReceiveWriteRequests:(NSArray<CBATTRequest *> *)requests;
/** Publishing an L2CAP channel finished. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral didPublishL2CAPChannel:(CBL2CAPPSM)PSM error:(nullable NSError *)error;
/** Withdrawing an L2CAP channel finished. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral didUnpublishL2CAPChannel:(CBL2CAPPSM)PSM error:(nullable NSError *)error;
/** A central opened a published L2CAP channel. */
- (void)peripheralManager:(CBPeripheralManager *)peripheral didOpenL2CAPChannel:(nullable CBL2CAPChannel *)channel error:(nullable NSError *)error;
@end

NS_ASSUME_NONNULL_END

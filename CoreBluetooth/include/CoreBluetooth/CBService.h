#import <CoreBluetooth/CBAttribute.h>

@class CBCharacteristic, CBPeripheral;

NS_ASSUME_NONNULL_BEGIN

/** A service of a remote peripheral. */
@interface CBService : CBAttribute

/** The peripheral the service belongs to. */
@property (readonly, nullable, nonatomic) CBPeripheral *peripheral;

/** Whether the service is primary, rather than only included by another. */
@property (readonly, nonatomic) BOOL isPrimary;

/** The services this one includes, once discovered. */
@property (retain, readonly, nullable) NSArray<CBService *> *includedServices;

/** The service's characteristics, once discovered. */
@property (retain, readonly, nullable) NSArray<CBCharacteristic *> *characteristics;

@end

/** A service that a peripheral manager publishes. */
@interface CBMutableService : CBService

/** The services this one includes. */
@property (retain, readwrite, nullable) NSArray<CBService *> *includedServices;

/** The service's characteristics. */
@property (retain, readwrite, nullable) NSArray<CBCharacteristic *> *characteristics;

/** Makes a service with a UUID, primary or secondary. */
- (instancetype)initWithType:(CBUUID *)UUID primary:(BOOL)isPrimary;

@end

NS_ASSUME_NONNULL_END

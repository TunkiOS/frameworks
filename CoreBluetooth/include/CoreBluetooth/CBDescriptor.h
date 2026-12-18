#import <CoreBluetooth/CBAttribute.h>

@class CBCharacteristic;

NS_ASSUME_NONNULL_BEGIN

/** A descriptor of a remote characteristic. */
@interface CBDescriptor : CBAttribute

/** The characteristic the descriptor belongs to. */
@property (readonly, nullable, nonatomic) CBCharacteristic *characteristic;

/** The descriptor's value, whose type depends on the descriptor's UUID. */
@property (retain, readonly, nullable) id value;

@end

/** A descriptor that a peripheral manager publishes. */
@interface CBMutableDescriptor : CBDescriptor

/** Makes a descriptor. Only the user description and format descriptors may be published, with a string or data value. */
- (instancetype)initWithType:(CBUUID *)UUID value:(nullable id)value;

@end

NS_ASSUME_NONNULL_END

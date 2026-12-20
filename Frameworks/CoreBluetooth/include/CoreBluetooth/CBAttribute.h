#import <Foundation/Foundation.h>

@class CBUUID;

NS_ASSUME_NONNULL_BEGIN

/** A service, characteristic or descriptor: something with a UUID in a device's attribute table. */
@interface CBAttribute : NSObject

/** The attribute's UUID. */
@property (nonatomic, readonly) CBUUID *UUID;

@end

NS_ASSUME_NONNULL_END

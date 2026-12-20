#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** The other end of a Bluetooth link: a peripheral or a central. */
@interface CBPeer : NSObject <NSCopying>

/** A stable identifier for the device, the same across connections. */
@property (nonatomic, readonly) NSUUID *identifier;

@end

NS_ASSUME_NONNULL_END

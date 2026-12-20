#import <CoreBluetooth/CBPeer.h>

NS_ASSUME_NONNULL_BEGIN

/** A remote central that has connected to a local peripheral manager. */
@interface CBCentral : CBPeer

/** The most bytes a single notification or indication to this central can carry. */
@property (readonly, nonatomic) NSUInteger maximumUpdateValueLength;

@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <CoreBluetooth/CBPeer.h>

NS_ASSUME_NONNULL_BEGIN

/** The protocol/service multiplexer number of an L2CAP channel. */
typedef uint16_t CBL2CAPPSM;

/** An open L2CAP channel to a remote device. */
@interface CBL2CAPChannel : NSObject

/** The device at the other end. */
@property (readonly, nonatomic) CBPeer *peer;

/** The stream for data arriving on the channel. */
@property (readonly, nonatomic) NSInputStream *inputStream;

/** The stream for data to send on the channel. */
@property (readonly, nonatomic) NSOutputStream *outputStream;

/** The channel's PSM. */
@property (readonly, nonatomic) CBL2CAPPSM PSM;

@end

NS_ASSUME_NONNULL_END

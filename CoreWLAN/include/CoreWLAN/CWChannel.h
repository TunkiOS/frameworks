#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>
#import <CoreWLAN/CoreWLANTypes.h>

NS_ASSUME_NONNULL_BEGIN

/** A radio channel: its number, width and band. Instances are immutable. */
CW_CLASS_AVAILABLE(10_7)
@interface CWChannel : NSObject <NSCopying, NSSecureCoding>

/** The channel's number within its band. */
@property (readonly) NSInteger channelNumber CW_AVAILABLE(10_7);

/** How wide the channel is. */
@property (readonly) CWChannelWidth channelWidth CW_AVAILABLE(10_7);

/** The band the channel is in. */
@property (readonly) CWChannelBand channelBand CW_AVAILABLE(10_7);

/** Whether another channel has the same number, width and band. */
- (BOOL)isEqualToChannel:(CWChannel *)channel CW_AVAILABLE(10_7);

@end

NS_ASSUME_NONNULL_END

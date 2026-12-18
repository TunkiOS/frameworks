#import <Foundation/Foundation.h>

@class CBCentral, CBCharacteristic;

NS_ASSUME_NONNULL_BEGIN

/** A read or write that a remote central asked of a published characteristic. */
@interface CBATTRequest : NSObject

/** The central that made the request. */
@property (readonly, nonatomic) CBCentral *central;

/** The characteristic the request is for. */
@property (readonly, nonatomic) CBCharacteristic *characteristic;

/** The position in the value where the read or write starts. */
@property (readonly, nonatomic) NSUInteger offset;

/** For a read, the value to answer with; for a write, what the central wrote. */
@property (copy, nullable) NSData *value;

@end

NS_ASSUME_NONNULL_END

// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A place on the earth, and when somebody was there.
__attribute__((visibility("default")))
@interface RTLocation : NSObject <NSCopying>

/// A place in degrees, which is right to a number of meters.
- (instancetype)initWithLatitude:(double)latitude longitude:(double)longitude horizontalUncertainty:(double)uncertainty date:(nullable NSDate *)date;

/// The latitude in degrees.
@property double latitude;
/// The longitude in degrees.
@property double longitude;
/// How many meters the place may be off.
@property double horizontalUncertainty;
/// How many meters the place may be off.
@property (readonly) double uncertainty;
/// When somebody was there.
@property (readonly, nullable) NSDate *date;

@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class CIFilter;

/// An object that makes filters of the names it was registered for.
@protocol CIFilterConstructor

/// Makes the filter with a name; nil when it cannot.
- (nullable CIFilter *)filterWithName:(NSString *)name;

@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What the Swift initializers of this framework need from Objective-C. Not part of the
/// system's interface.
@interface NSObject (AppKitInitializers)

/// Initializes the receiver, which was allocated and not yet initialized, lets it go, and
/// returns the object given in its place, as an initializer that hands out an existing
/// object (a shared image or color) does.
- (instancetype)initCompatReplacedBy:(id)replacement NS_SWIFT_NAME(init(_compatReplacedBy:));

@end

NS_ASSUME_NONNULL_END

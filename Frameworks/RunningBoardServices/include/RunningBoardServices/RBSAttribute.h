// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// One thing that an assertion asks for its target. Only subclasses have instances.
__attribute__((visibility("default")))
@interface RBSAttribute : NSObject <NSCopying>

/// Raises an exception: attributes come from the class methods of subclasses.
- (instancetype)init;

@end

NS_ASSUME_NONNULL_END

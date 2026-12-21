#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

NS_ASSUME_NONNULL_BEGIN

/// How a Force Touch trackpad should respond to pressure while the pointer is over a view.
API_AVAILABLE(macos(10.10.3))
@interface NSPressureConfiguration : NSObject
/// The behavior the trackpad is given.
@property(readonly) NSPressureBehavior pressureBehavior;
/// Makes a configuration with the behavior.
- (instancetype)initWithPressureBehavior:(NSPressureBehavior)pressureBehavior NS_DESIGNATED_INITIALIZER;
/// Makes the configuration the trackpad's current one.
- (void)set;
@end

@interface NSView (NSPressureConfiguration)
/// The configuration the trackpad takes while the pointer is over the view; none until set.
@property(nullable, strong) NSPressureConfiguration *pressureConfiguration API_AVAILABLE(macos(10.11));
@end

NS_ASSUME_NONNULL_END

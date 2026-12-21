#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// What plays a haptic pattern on a trackpad that can.
@protocol NSHapticFeedbackPerformer <NSObject>
@required
/// Plays the pattern, now or when the screen next updates.
- (void)performFeedbackPattern:(NSHapticFeedbackPattern)pattern performanceTime:(NSHapticFeedbackPerformanceTime)performanceTime;
@end

/// Where the object that plays haptic patterns is found.
API_AVAILABLE(macos(10.11))
@interface NSHapticFeedbackManager : NSObject
/// The performer every part of the application shares.
@property (class, readonly, strong) id<NSHapticFeedbackPerformer> defaultPerformer;
@end

NS_ASSUME_NONNULL_END

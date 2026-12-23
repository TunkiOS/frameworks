#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIWindowScene, UIView;

/// The timing of the frame being updated, given to update link actions.
API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIUpdateInfo : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// The update in progress for a window scene, or nil outside one.
+ (nullable instancetype)currentUpdateInfoForWindowScene:(UIWindowScene *)windowScene NS_SWIFT_NAME(current(for:));
/// The update in progress for a view's window, or nil outside one.
+ (nullable instancetype)currentUpdateInfoForView:(UIView *)view NS_SWIFT_NAME(current(for:));
/// The time to draw the frame's content for, in the system's uptime.
@property (nonatomic, readonly) NSTimeInterval modelTime;
/// When the frame's work has to be done.
@property (nonatomic, readonly) NSTimeInterval completionDeadlineTime;
/// When the frame should reach the screen.
@property (nonatomic, readonly) NSTimeInterval estimatedPresentationTime;
/// Whether the frame goes to the screen as soon as it is committed.
@property (nonatomic, readonly, getter=isImmediatePresentationExpected) BOOL immediatePresentationExpected;
/// Whether late events will be handled for this frame.
@property (nonatomic, readonly, getter=isLowLatencyEventDispatchConfirmed) BOOL lowLatencyEventDispatchConfirmed;
/// Whether the low-latency phases are running now.
@property (nonatomic, readonly, getter=isPerformingLowLatencyPhases) BOOL performingLowLatencyPhases;
@end

NS_ASSUME_NONNULL_END

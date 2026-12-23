#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A point in the work done for each frame at which an update link may run
/// an action. The phases come in the order listed.
API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIUpdateActionPhase : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// Just after an update is scheduled.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterUpdateScheduled;
/// Before events are handled.
@property (class, nonatomic, readonly) UIUpdateActionPhase *beforeEventDispatch;
/// After events are handled.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterEventDispatch;
/// Before display links fire.
@property (class, nonatomic, readonly) UIUpdateActionPhase *beforeCADisplayLinkDispatch;
/// After display links fire.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterCADisplayLinkDispatch;
/// Before the frame's changes are committed.
@property (class, nonatomic, readonly) UIUpdateActionPhase *beforeCATransactionCommit;
/// After the frame's changes are committed.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterCATransactionCommit;
/// Before late events are handled, for low-latency updates.
@property (class, nonatomic, readonly) UIUpdateActionPhase *beforeLowLatencyEventDispatch;
/// After late events are handled.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterLowLatencyEventDispatch;
/// Before the late changes are committed.
@property (class, nonatomic, readonly) UIUpdateActionPhase *beforeLowLatencyCATransactionCommit;
/// After the late changes are committed.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterLowLatencyCATransactionCommit;
/// Once the update is done.
@property (class, nonatomic, readonly) UIUpdateActionPhase *afterUpdateComplete;
@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>

NS_ASSUME_NONNULL_BEGIN

/// How far a folding device is open.
typedef NS_ENUM(NSInteger, UIHingeStatus) {
    /// Not known, or the device has no hinge.
    UIHingeStatusUnknown = 0,
    /// Folded shut.
    UIHingeStatusClosed = 1,
    /// Part way open.
    UIHingeStatusPartiallyOpen = 2,
    /// Flat open.
    UIHingeStatusFullyOpen = 3,
} NS_SWIFT_NAME(UIHinge.Status) API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);

/// The hinge of a folding device: how far open it is and at what angle.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIHinge : NSObject <NSCopying>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// How far open the device is.
@property (nonatomic, readonly) UIHingeStatus status;
/// The angle between the halves, in degrees.
@property (nonatomic, readonly) CGFloat angle;
/// A hinge of the values.
- (instancetype)initWithCompatStatus:(UIHingeStatus)status angle:(CGFloat)angle NS_DESIGNATED_INITIALIZER;
@end

/// A change of the device's hinge.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIHingeInteraction.Update) NS_SWIFT_UI_ACTOR
@interface UIHingeInteractionUpdate : NSObject <NSCopying>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// The hinge now; nil on a device without one.
@property (nonatomic, readonly, copy, nullable) UIHinge *hinge;
/// An update of the hinge.
- (instancetype)initWithCompatHinge:(nullable UIHinge *)hinge NS_DESIGNATED_INITIALIZER;
@end

/// Calls a handler as the device's hinge moves. No device here has a
/// hinge, so the handler is called only when a platform layer reports one.
API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIHingeInteraction : NSObject <UIInteraction>
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// An interaction that calls the handler with each change.
- (instancetype)initWithUpdateHandler:(void(^)(UIHingeInteraction *, UIHingeInteractionUpdate *))updateHandler NS_DESIGNATED_INITIALIZER;
/// Whether the handler is called; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
/// Calls the handler with the hinge, while the interaction is in a view
/// and turned on.
- (void)_compatHingeDidChange:(nullable UIHinge *)hinge;
@end

NS_ASSUME_NONNULL_END

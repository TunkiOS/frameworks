#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@class UIPencilHoverPose, UIPencilInteractionTap, UIPencilInteractionSqueeze;
@protocol UIPencilInteractionDelegate;

/// What the user chose, in Settings, for a pencil tap or squeeze to do.
typedef NS_ENUM(NSInteger, UIPencilPreferredAction) {
    /// Nothing.
    UIPencilPreferredActionIgnore = 0,
    /// Switch between the current tool and the eraser.
    UIPencilPreferredActionSwitchEraser,
    /// Switch between the current tool and the last one.
    UIPencilPreferredActionSwitchPrevious,
    /// Show the colour palette.
    UIPencilPreferredActionShowColorPalette,
    /// Show the ink attributes.
    UIPencilPreferredActionShowInkAttributes API_AVAILABLE(ios(16.0), visionos(26.2)),
    /// Show a palette of tools for where the pencil is.
    UIPencilPreferredActionShowContextualPalette API_AVAILABLE(ios(17.5), visionos(26.2)),
    /// Run the shortcut the user picked.
    UIPencilPreferredActionRunSystemShortcut API_AVAILABLE(ios(17.5), visionos(26.2)),
} API_AVAILABLE(ios(12.1), visionos(26.2)) API_UNAVAILABLE(watchos, tvos);

/// Where a pencil squeeze is in its life.
typedef NS_ENUM(NSUInteger, UIPencilInteractionPhase) {
    /// The squeeze began.
    UIPencilInteractionPhaseBegan,
    /// The squeeze changed.
    UIPencilInteractionPhaseChanged,
    /// The squeeze ended.
    UIPencilInteractionPhaseEnded,
    /// The squeeze was cut short.
    UIPencilInteractionPhaseCancelled,
} API_AVAILABLE(ios(17.5), visionos(26.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIPencilInteraction.Phase);

/// Hears taps and squeezes on a pencil. There is no pencil here, so they
/// come only from a platform layer, through the _compat methods.
API_AVAILABLE(ios(12.1), visionos(26.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPencilInteraction : NSObject <UIInteraction>
/// What a tap should do: switch to the eraser, the system's default.
@property (class, nonatomic, readonly) UIPencilPreferredAction preferredTapAction;
/// What a squeeze should do: show the contextual palette, the system's default.
@property (class, nonatomic, readonly) UIPencilPreferredAction preferredSqueezeAction API_AVAILABLE(ios(17.5), visionos(26.2));
/// Whether only the pencil should draw; NO.
@property (class, nonatomic, readonly) BOOL prefersPencilOnlyDrawing;
/// Whether a hovering pencil should preview its tool; YES.
@property (class, nonatomic, readonly) BOOL prefersHoverToolPreview API_AVAILABLE(ios(17.5), visionos(26.2));
/// An interaction with the delegate.
- (instancetype)initWithDelegate:(id<UIPencilInteractionDelegate>)delegate API_AVAILABLE(ios(17.5), visionos(26.2));
/// The object told about taps and squeezes; not retained.
@property (nonatomic, weak, nullable) id<UIPencilInteractionDelegate> delegate;
/// Whether the interaction hears the pencil; YES at first.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The view the interaction was added to; not retained. Declared again
/// here, without the protocol's weak, so that Swift can give it as a
/// computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;

/// Tells the delegate of a tap at the time, with the pose of a hovering
/// pencil if there was one.
- (void)_compatTapAtTimestamp:(NSTimeInterval)timestamp hoverPose:(nullable UIPencilHoverPose *)hoverPose;
/// Tells the delegate of a squeeze in the phase.
- (void)_compatSqueezeWithPhase:(UIPencilInteractionPhase)phase timestamp:(NSTimeInterval)timestamp hoverPose:(nullable UIPencilHoverPose *)hoverPose;
@end

/// Where a hovering pencil is and how it is held.
API_AVAILABLE(ios(17.5), visionos(26.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPencilHoverPose : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// The tip's position in the view.
@property (nonatomic, readonly, assign) CGPoint location;
/// The height above the screen, from 0 to 1.
@property (nonatomic, readonly, assign) CGFloat zOffset;
/// The direction the pencil points, in radians.
@property (nonatomic, readonly, assign) CGFloat azimuthAngle;
/// That direction as a unit vector.
@property (nonatomic, readonly, assign) CGVector azimuthUnitVector;
/// The angle from the screen, in radians.
@property (nonatomic, readonly, assign) CGFloat altitudeAngle;
/// The turn about the pencil's own axis, in radians.
@property (nonatomic, readonly, assign) CGFloat rollAngle;
/// A pose of the values.
- (instancetype)initWithCompatLocation:(CGPoint)location zOffset:(CGFloat)zOffset azimuthAngle:(CGFloat)azimuthAngle altitudeAngle:(CGFloat)altitudeAngle rollAngle:(CGFloat)rollAngle NS_DESIGNATED_INITIALIZER;
@end

/// A tap on the pencil.
API_AVAILABLE(ios(17.5), visionos(26.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIPencilInteraction.Tap) NS_SWIFT_UI_ACTOR
@interface UIPencilInteractionTap : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// When the tap happened.
@property (nonatomic, readonly, assign) NSTimeInterval timestamp;
/// Where the pencil hovered, if it did.
@property (nonatomic, readonly, strong, nullable) UIPencilHoverPose *hoverPose;
/// A tap of the values.
- (instancetype)initWithCompatTimestamp:(NSTimeInterval)timestamp hoverPose:(nullable UIPencilHoverPose *)hoverPose NS_DESIGNATED_INITIALIZER;
@end

/// A squeeze of the pencil.
API_AVAILABLE(ios(17.5), visionos(26.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UIPencilInteraction.Squeeze) NS_SWIFT_UI_ACTOR
@interface UIPencilInteractionSqueeze : NSObject
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// When the squeeze changed.
@property (nonatomic, readonly, assign) NSTimeInterval timestamp;
/// Where the squeeze is in its life.
@property (nonatomic, readonly, assign) UIPencilInteractionPhase phase;
/// Where the pencil hovered, if it did.
@property (nonatomic, readonly, strong, nullable) UIPencilHoverPose *hoverPose;
/// A squeeze of the values.
- (instancetype)initWithCompatPhase:(UIPencilInteractionPhase)phase timestamp:(NSTimeInterval)timestamp hoverPose:(nullable UIPencilHoverPose *)hoverPose NS_DESIGNATED_INITIALIZER;
@end

/// Hears about taps and squeezes on a pencil.
API_AVAILABLE(ios(12.1), visionos(26.2)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@protocol UIPencilInteractionDelegate <NSObject>
@optional
/// The pencil was tapped; replaced by pencilInteraction:didReceiveTap:.
- (void)pencilInteractionDidTap:(UIPencilInteraction *)interaction API_DEPRECATED("Use pencilInteraction(_:didReceiveTap:) instead", ios(12.1, 17.5), visionos(1.0, 1.2));
/// The pencil was tapped.
- (void)pencilInteraction:(UIPencilInteraction *)interaction didReceiveTap:(UIPencilInteractionTap *)tap API_AVAILABLE(ios(17.5), visionos(26.2)) NS_SWIFT_NAME(pencilInteraction(_:didReceiveTap:));
/// The pencil was squeezed.
- (void)pencilInteraction:(UIPencilInteraction *)interaction didReceiveSqueeze:(UIPencilInteractionSqueeze *)squeeze API_AVAILABLE(ios(17.5), visionos(26.2)) NS_SWIFT_NAME(pencilInteraction(_:didReceiveSqueeze:));
@end

NS_ASSUME_NONNULL_END

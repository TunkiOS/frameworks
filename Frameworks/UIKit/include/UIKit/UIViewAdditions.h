#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIInterface.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIViewAnimation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIGestureRecognizer;

/// What a view's content means for the direction it is laid out in.
typedef NS_ENUM(NSInteger, UISemanticContentAttribute) {
    /// Nothing said: the content follows the interface's direction.
    UISemanticContentAttributeUnspecified = 0,
    /// Playback controls, which keep left to right.
    UISemanticContentAttributePlayback,
    /// Controls that move in a direction on screen, which keep left to right.
    UISemanticContentAttributeSpatial,
    /// Always left to right.
    UISemanticContentAttributeForceLeftToRight,
    /// Always right to left.
    UISemanticContentAttributeForceRightToLeft,
} API_AVAILABLE(ios(9.0));

/// The direction a view's content runs in.
@interface UIView (UIViewLayoutDirection)
/// What the content means for its direction; unspecified by default.
@property (nonatomic) UISemanticContentAttribute semanticContentAttribute API_AVAILABLE(ios(9.0));
/// The direction an attribute gives in a left-to-right interface.
+ (UIUserInterfaceLayoutDirection)userInterfaceLayoutDirectionForSemanticContentAttribute:(UISemanticContentAttribute)attribute API_AVAILABLE(ios(9.0));
/// The direction an attribute gives where the interface runs in the given
/// direction: unspecified content follows it, forced content keeps its own,
/// and the rest runs left to right.
+ (UIUserInterfaceLayoutDirection)userInterfaceLayoutDirectionForSemanticContentAttribute:(UISemanticContentAttribute)semanticContentAttribute relativeToLayoutDirection:(UIUserInterfaceLayoutDirection)layoutDirection API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The direction to arrange the view's own content in: its attribute,
/// relative to the layout direction of its traits.
@property (readonly, nonatomic) UIUserInterfaceLayoutDirection effectiveUserInterfaceLayoutDirection API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
@end

/// The parts of a view's geometry and drawing kept in its layer, and the
/// conversions a view answers as a coordinate space.
@interface UIView (UIViewGeometryAdditions)
/// The point of the bounds that the center refers to, in unit coordinates;
/// the layer's anchor point. The middle by default.
@property (nonatomic) CGPoint anchorPoint API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// Pixels per point of the layer's content; the layer's contents scale.
@property (nonatomic) CGFloat contentScaleFactor API_AVAILABLE(ios(4.0));
/// Whether a view that is not opaque is cleared before it draws; YES by default.
@property (nonatomic) BOOL clearsContextBeforeDrawing;
/// The view's bounds in another view's coordinates.
- (CGRect)frameInView:(UIView *)referenceView API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// Whether a recognizer attached to the view may begin; YES unless a
/// subclass says otherwise.
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer API_AVAILABLE(ios(6.0));
/// Makes the first responder in the view, or the view itself, resign;
/// returns whether no first responder is left in it. With `force`, the
/// responder resigns whatever it answers to `canResignFirstResponder`.
- (BOOL)endEditing:(BOOL)force;
@end

/// Property updates: a pass before layout in which a view sets its
/// properties from what it observes.
@interface UIView (UIViewPropertyUpdates)
/// Marks the view as needing its properties updated; the next layout of the
/// view, or `updatePropertiesIfNeeded`, runs `updateProperties`.
- (void)setNeedsUpdateProperties API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Called to update the view's properties; a subclass overrides it and
/// calls super. Does nothing here.
- (void)updateProperties NS_REQUIRES_SUPER API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Runs `updateProperties` on the view and the views below it that are
/// marked, before the next layout would. A new view is marked.
- (void)updatePropertiesIfNeeded API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

/// What state restoration keeps of a view.
@interface UIView (UIStateRestoration)
/// The name that marks the view for restoration; nil by default.
@property (nullable, nonatomic, copy) NSString *restorationIdentifier API_AVAILABLE(ios(6.0));
/// Writes the view's restorable state; nothing here, for subclasses.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(ios(6.0));
/// Reads back the view's restorable state; nothing here, for subclasses.
- (void)decodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(ios(6.0));
@end

/// A view's stretchable part, deprecated since iOS 6 and so written apart:
/// Swift cannot implement a member that Mac Catalyst never had.
@interface UIView (UIViewContentStretch)
/// The part of the view that stretches, in unit coordinates; the unit
/// rectangle by default, and kept, not used.
@property (nonatomic) CGRect contentStretch API_DEPRECATED("", ios(3.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
@end

NS_ASSUME_NONNULL_END

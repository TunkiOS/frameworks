#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIViewAnimation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIFocusEffect, UIFocusUpdateContext, UIFocusMovementHint, UIFocusAnimationCoordinator;
@protocol UIFocusItemContainer;

/// The directions focus can move in.
typedef NS_OPTIONS(NSUInteger, UIFocusHeading) {
    /// No direction.
    UIFocusHeadingNone          = 0,
    /// Up.
    UIFocusHeadingUp            = 1 << 0,
    /// Down.
    UIFocusHeadingDown          = 1 << 1,
    /// Left.
    UIFocusHeadingLeft          = 1 << 2,
    /// Right.
    UIFocusHeadingRight         = 1 << 3,
    /// To the next item, as the Tab key moves.
    UIFocusHeadingNext          = 1 << 4,
    /// To the previous item.
    UIFocusHeadingPrevious      = 1 << 5,
    /// To the first item.
    UIFocusHeadingFirst API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) = 1 << 8,
    /// To the last item.
    UIFocusHeadingLast API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) = 1 << 9,
} API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// Whether an item hands focus on to the items inside it.
typedef NS_ENUM(NSInteger, UIFocusItemDeferralMode) {
    /// As the system decides.
    UIFocusItemDeferralModeAutomatic,
    /// Always.
    UIFocusItemDeferralModeAlways,
    /// Never.
    UIFocusItemDeferralModeNever,
} API_AVAILABLE(ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);

/// The name of a sound played as focus moves.
typedef NSString * UIFocusSoundIdentifier NS_TYPED_EXTENSIBLE_ENUM API_UNAVAILABLE(watchos);

/// How strongly a focus group asks to be the one focused.
typedef NSInteger UIFocusGroupPriority NS_TYPED_EXTENSIBLE_ENUM API_UNAVAILABLE(watchos);

/// The group is not preferred.
static const UIFocusGroupPriority UIFocusGroupPriorityIgnored API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) = 0;
/// The priority of the group that held focus last.
static const UIFocusGroupPriority UIFocusGroupPriorityPreviouslyFocused API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) = 1000;
/// A priority above the group that held focus last.
static const UIFocusGroupPriority UIFocusGroupPriorityPrioritized API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) = 2000;
/// The priority of the group that holds focus.
static const UIFocusGroupPriority UIFocusGroupPriorityCurrentlyFocused API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos) = NSIntegerMax;

/// An object in the tree that focus moves through: it can say where focus
/// should go inside it and hears when focus moves.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIFocusEnvironment <NSObject>
/// The environments inside this one that focus should go to first.
@property (nonatomic, readonly, copy) NSArray<id<UIFocusEnvironment>> *preferredFocusEnvironments;
/// The environment this one is inside; not retained.
@property (nonatomic, weak, readonly, nullable) id<UIFocusEnvironment> parentFocusEnvironment NS_SWIFT_NAME(parentFocusEnvironment) API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
/// The object that holds this environment's focusable items.
@property (nonatomic, readonly, nullable, strong) id<UIFocusItemContainer> focusItemContainer API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
/// Asks for focus to be updated, at the next chance, from this environment.
- (void)setNeedsFocusUpdate;
/// Updates focus now if an update was asked for.
- (void)updateFocusIfNeeded;
/// Whether focus may move as the context describes.
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context;
/// Focus moved as the context describes.
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator;
@optional
/// The sound to play as focus moves; tvOS only.
- (nullable UIFocusSoundIdentifier)soundIdentifierForFocusUpdateInContext:(UIFocusUpdateContext *)context API_AVAILABLE(tvos(11.0)) API_UNAVAILABLE(ios, watchos, visionos);
/// The view focus should go to first; replaced by preferredFocusEnvironments.
@property (nonatomic, weak, readonly, nullable) UIView *preferredFocusedView API_DEPRECATED_WITH_REPLACEMENT("preferredFocusEnvironments", ios(9.0, 10.0)) API_UNAVAILABLE(visionos, watchos);
/// The name of the focus group this environment belongs to.
@property (nonatomic, readonly, nullable, copy) NSString *focusGroupIdentifier API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// An environment that can itself hold focus.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIFocusItem <UIFocusEnvironment>
/// Whether the item can hold focus now.
@property(nonatomic, readonly) BOOL canBecomeFocused;
/// The item's frame, in its container's coordinate space.
@property (nonatomic, readonly) CGRect frame API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
@optional
/// How the item shows that it has focus.
@property (nonatomic, nullable, readonly, copy) UIFocusEffect *focusEffect API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos);
/// The priority of the item's group.
@property (nonatomic, readonly) UIFocusGroupPriority focusGroupPriority API_AVAILABLE(ios(15.0))  API_UNAVAILABLE(tvos, watchos);
/// Whether the item hands focus on to the items inside it.
@property (nonatomic, readonly) UIFocusItemDeferralMode focusItemDeferralMode;
/// Whether the item lets focus pass through to the items behind it.
@property (nonatomic, readonly) BOOL isTransparentFocusItem API_AVAILABLE(ios(15.0), tvos(18.0)) API_UNAVAILABLE(watchos);
/// Focus may soon move from the item as the hint describes.
- (void)didHintFocusMovement:(UIFocusMovementHint *)hint API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos);
@end

/// Holds focus items and finds them by area.
API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIFocusItemContainer <NSObject>
/// The space the items' frames are in.
@property (nonatomic, readonly, strong) id<UICoordinateSpace> coordinateSpace;
/// The items whose frames meet the rectangle.
- (NSArray<id<UIFocusItem>> *)focusItemsInRect:(CGRect)rect;
@end

/// A container whose items scroll.
API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIFocusItemScrollableContainer <UIFocusItemContainer>
/// How far the content is scrolled.
@property (nonatomic, readwrite) CGPoint contentOffset;
/// The size of all the content.
@property (nonatomic, readonly) CGSize contentSize;
/// The size of the part shown.
@property (nonatomic, readonly) CGSize visibleSize;
@end

/// Where focus is moving from and to.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFocusUpdateContext : NSObject
/// The item that held focus; not retained.
@property (nonatomic, weak, readonly, nullable) id<UIFocusItem> previouslyFocusedItem API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The item that is to hold focus; not retained.
@property (nonatomic, weak, readonly, nullable) id<UIFocusItem> nextFocusedItem API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The direction focus is moving.
@property (nonatomic, assign, readonly) UIFocusHeading focusHeading;
@end

/// The items of a focus update as views.
@interface UIFocusUpdateContext (UIKitAdditions)
/// The item that held focus, when it is a view; not retained.
@property (nonatomic, weak, readonly, nullable) UIView *previouslyFocusedView;
/// The item that is to hold focus, when it is a view; not retained.
@property (nonatomic, weak, readonly, nullable) UIView *nextFocusedView;
@end

/// The focus members of a view.
@interface UIView (UIFocus) <UIFocusItem, UIFocusItemContainer>
/// Whether the view can hold focus; NO unless a subclass says otherwise, as
/// text fields, text views and the cells of tables and collection views do.
@property (nonatomic, readonly) BOOL canBecomeFocused API_AVAILABLE(ios(9.0));
/// Whether the view holds focus.
@property (nonatomic, readonly, getter=isFocused) BOOL focused API_AVAILABLE(ios(9.0));
/// The name of the view's focus group; at first nil, but for controls and
/// scroll views, which are each a group of their own.
@property (nonatomic, readwrite, nullable, copy) NSString *focusGroupIdentifier API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos);
/// The priority of the view's group; ignored at first.
@property (nonatomic, readwrite) UIFocusGroupPriority focusGroupPriority API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// How the view shows focus; a copy of what was set, or a plain effect.
@property (nonatomic, readwrite, nullable, copy) UIFocusEffect *focusEffect API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the view hands focus on to the items inside it; automatic at
/// first, and always for text fields and text views.
@property (nonatomic, readwrite) UIFocusItemDeferralMode focusItemDeferralMode API_AVAILABLE(ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
/// None: a view offers no preferred environments of its own.
@property (nonatomic, readonly, copy) NSArray<id<UIFocusEnvironment>> *preferredFocusEnvironments;
/// The view controller whose root view this is, else the superview.
@property (nonatomic, weak, readonly, nullable) id<UIFocusEnvironment> parentFocusEnvironment NS_SWIFT_NAME(parentFocusEnvironment);
/// The view itself.
@property (nonatomic, readonly, nullable, strong) id<UIFocusItemContainer> focusItemContainer;
/// Asks the view's focus system to update focus.
- (void)setNeedsFocusUpdate;
/// Updates focus now if the view's focus system was asked to.
- (void)updateFocusIfNeeded;
/// YES: a view lets focus move.
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context;
/// Does nothing; subclasses override it.
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator;
/// Whether focus passes through the view to the items behind it; YES.
@property (nonatomic, readonly) BOOL isTransparentFocusItem;
/// The view, whose bounds the frames of its subviews are given in.
@property (nonatomic, readonly, strong) id<UICoordinateSpace> coordinateSpace;
/// The subviews whose frames meet the rectangle, in the view's bounds.
- (NSArray<id<UIFocusItem>> *)focusItemsInRect:(CGRect)rect;
@end

/// The focus members of a view controller.
@interface UIViewController (UIFocus) <UIFocusEnvironment>
/// Whether focus goes back to where it was when the controller comes back; YES at first.
@property (nonatomic) BOOL restoresFocusAfterTransition API_AVAILABLE(ios(10.0));
/// The name of the controller's focus group; nil at first.
@property (nonatomic, readwrite, nullable, copy) NSString *focusGroupIdentifier API_UNAVAILABLE(tvos, watchos) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The controller's view.
@property (nonatomic, readonly, copy) NSArray<id<UIFocusEnvironment>> *preferredFocusEnvironments;
/// The superview of the controller's view, else the parent controller.
@property (nonatomic, weak, readonly, nullable) id<UIFocusEnvironment> parentFocusEnvironment NS_SWIFT_NAME(parentFocusEnvironment);
/// The superview of the controller's view; nil while the view is in no hierarchy.
@property (nonatomic, readonly, nullable, strong) id<UIFocusItemContainer> focusItemContainer;
/// Asks the focus system to update focus.
- (void)setNeedsFocusUpdate;
/// Updates focus now if asked to.
- (void)updateFocusIfNeeded;
/// YES: a view controller lets focus move.
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context;
/// Does nothing; subclasses override it.
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator;
@end

NS_ASSUME_NONNULL_END

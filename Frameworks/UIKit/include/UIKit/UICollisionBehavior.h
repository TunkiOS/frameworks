#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

@class UICollisionBehavior, UIBezierPath;

/// What items of a collision behaviour collide with.
typedef NS_OPTIONS(NSUInteger, UICollisionBehaviorMode) {
    /// Each other.
    UICollisionBehaviorModeItems = 1 << 0,
    /// The boundaries.
    UICollisionBehaviorModeBoundaries = 1 << 1,
    /// Both.
    UICollisionBehaviorModeEverything = NSUIntegerMax
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UICollisionBehavior.Mode);

/// What a collision behaviour tells of contacts starting and ending.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UICollisionBehaviorDelegate <NSObject>
@optional
/// Two items started touching at a point.
- (void)collisionBehavior:(UICollisionBehavior *)behavior beganContactForItem:(id<UIDynamicItem>)item1 withItem:(id<UIDynamicItem>)item2 atPoint:(CGPoint)p;
/// Two items stopped touching.
- (void)collisionBehavior:(UICollisionBehavior *)behavior endedContactForItem:(id<UIDynamicItem>)item1 withItem:(id<UIDynamicItem>)item2;
/// An item started touching a boundary; the reference bounds have a nil identifier.
- (void)collisionBehavior:(UICollisionBehavior *)behavior beganContactForItem:(id<UIDynamicItem>)item withBoundaryIdentifier:(nullable id<NSCopying>)identifier atPoint:(CGPoint)p;
/// An item stopped touching a boundary.
- (void)collisionBehavior:(UICollisionBehavior *)behavior endedContactForItem:(id<UIDynamicItem>)item withBoundaryIdentifier:(nullable id<NSCopying>)identifier;
@end

/// Keeps items from passing through each other and through boundaries.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UICollisionBehavior : UIDynamicBehavior
/// Makes a behaviour for items.
- (instancetype)initWithItems:(NSArray<id<UIDynamicItem>> *)items NS_DESIGNATED_INITIALIZER;
/// Adds an item once.
- (void)addItem:(id<UIDynamicItem>)item;
/// Takes an item out.
- (void)removeItem:(id<UIDynamicItem>)item;
/// The items.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
/// What the items collide with; everything by default.
@property (nonatomic, readwrite) UICollisionBehaviorMode collisionMode;
/// Whether the animator's reference bounds are a boundary.
@property (nonatomic, readwrite) BOOL translatesReferenceBoundsIntoBoundary;
/// Makes the reference bounds, inset, a boundary.
- (void)setTranslatesReferenceBoundsIntoBoundaryWithInsets:(UIEdgeInsets)insets NS_SWIFT_NAME(setTranslatesReferenceBoundsIntoBoundary(with:));
/// Adds or replaces a boundary along a path's outline.
- (void)addBoundaryWithIdentifier:(id<NSCopying>)identifier forPath:(UIBezierPath *)bezierPath;
/// Adds or replaces a boundary along a line.
- (void)addBoundaryWithIdentifier:(id<NSCopying>)identifier fromPoint:(CGPoint)p1 toPoint:(CGPoint)p2;
/// The path of a boundary.
- (nullable UIBezierPath *)boundaryWithIdentifier:(id<NSCopying>)identifier;
/// Takes a boundary out.
- (void)removeBoundaryWithIdentifier:(id<NSCopying>)identifier;
/// The identifiers of the boundaries added, or nil for none.
@property (nullable, nonatomic, readonly, copy) NSArray<id<NSCopying>> *boundaryIdentifiers;
/// Takes every added boundary out; the reference bounds stay.
- (void)removeAllBoundaries;
/// The object told of contacts; not retained.
@property (nullable, nonatomic, weak, readwrite) id<UICollisionBehaviorDelegate> collisionDelegate;
@end

NS_ASSUME_NONNULL_END

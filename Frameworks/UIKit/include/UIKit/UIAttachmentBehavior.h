#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

/// What an attachment ties an item to.
typedef NS_ENUM(NSInteger, UIAttachmentBehaviorType) {
    /// Another item.
    UIAttachmentBehaviorTypeItems,
    /// A fixed anchor point.
    UIAttachmentBehaviorTypeAnchor
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIAttachmentBehavior.AttachmentType);

/// Ties a point of an item to an anchor or to a point of another item, as
/// a rod, a spring, a rope, a slide, a pin or a weld.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIAttachmentBehavior : UIDynamicBehavior
/// Ties an item's centre to an anchor.
- (instancetype)initWithItem:(id<UIDynamicItem>)item attachedToAnchor:(CGPoint)point;
/// Ties a point of an item, given from its centre, to an anchor.
- (instancetype)initWithItem:(id<UIDynamicItem>)item offsetFromCenter:(UIOffset)offset attachedToAnchor:(CGPoint)point NS_DESIGNATED_INITIALIZER;
/// Ties two items' centres together.
- (instancetype)initWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2;
/// Ties points of two items together.
- (instancetype)initWithItem:(id<UIDynamicItem>)item1 offsetFromCenter:(UIOffset)offset1 attachedToItem:(id<UIDynamicItem>)item2 offsetFromCenter:(UIOffset)offset2 NS_DESIGNATED_INITIALIZER;
/// The one or two items tied.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
/// Whether the tie is to an anchor or between items.
@property (readonly, nonatomic) UIAttachmentBehaviorType attachedBehaviorType;
/// The anchor.
@property (readwrite, nonatomic) CGPoint anchorPoint;
/// The distance kept.
@property (readwrite, nonatomic) CGFloat length;
/// The spring's damping ratio; 1 is critical.
@property (readwrite, nonatomic) CGFloat damping;
/// The spring's frequency in hertz; 0 makes the tie rigid.
@property (readwrite, nonatomic) CGFloat frequency;
/// How much a pin resists turning.
@property (readwrite, nonatomic) CGFloat frictionTorque API_AVAILABLE(ios(9.0));
/// How far a slide may go either way.
@property (readwrite, nonatomic) UIFloatRange attachmentRange API_AVAILABLE(ios(9.0));
@end

/// Ties of particular kinds.
@interface UIAttachmentBehavior (UIAttachmentBehaviorFactories)
/// Lets two items slide against each other along an axis, without turning.
+ (instancetype)slidingAttachmentWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2 attachmentAnchor:(CGPoint)point axisOfTranslation:(CGVector)axis API_AVAILABLE(ios(9.0));
/// Lets an item slide along an axis through an anchor, without turning.
+ (instancetype)slidingAttachmentWithItem:(id<UIDynamicItem>)item attachmentAnchor:(CGPoint)point axisOfTranslation:(CGVector)axis API_AVAILABLE(ios(9.0));
/// Keeps two points of items no farther apart than they start, as a rope.
+ (instancetype)limitAttachmentWithItem:(id<UIDynamicItem>)item1 offsetFromCenter:(UIOffset)offset1 attachedToItem:(id<UIDynamicItem>)item2 offsetFromCenter:(UIOffset)offset2 API_AVAILABLE(ios(9.0));
/// Welds two items together at a point.
+ (instancetype)fixedAttachmentWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2 attachmentAnchor:(CGPoint)point API_AVAILABLE(ios(9.0));
/// Pins two items together at a point, around which they may turn.
+ (instancetype)pinAttachmentWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2 attachmentAnchor:(CGPoint)point API_AVAILABLE(ios(9.0));
@end

NS_ASSUME_NONNULL_END

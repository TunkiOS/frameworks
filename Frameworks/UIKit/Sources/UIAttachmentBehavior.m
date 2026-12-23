#import <UIKit/UIKit.h>

// The attachment factories, written in Objective-C so that each makes an
// instance of the class it is sent to; the Swift body sets the kind of tie.

NS_ASSUME_NONNULL_BEGIN

@interface UIAttachmentBehavior (FactoryBodies)
- (void)_compatSetStyle:(NSInteger)style axis:(CGVector)axis anchor:(CGPoint)anchor;
@end

enum { UIAttachmentStyleSliding = 2, UIAttachmentStyleLimit = 3, UIAttachmentStyleFixed = 4, UIAttachmentStylePin = 5 };

@implementation UIAttachmentBehavior (UIAttachmentBehaviorFactories)

+ (instancetype)slidingAttachmentWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2 attachmentAnchor:(CGPoint)point axisOfTranslation:(CGVector)axis {
    UIAttachmentBehavior *behavior = [[self alloc] initWithItem:item1 attachedToItem:item2];
    [behavior _compatSetStyle:UIAttachmentStyleSliding axis:axis anchor:point];
    return behavior;
}

+ (instancetype)slidingAttachmentWithItem:(id<UIDynamicItem>)item attachmentAnchor:(CGPoint)point axisOfTranslation:(CGVector)axis {
    UIAttachmentBehavior *behavior = [[self alloc] initWithItem:item attachedToAnchor:point];
    [behavior _compatSetStyle:UIAttachmentStyleSliding axis:axis anchor:point];
    return behavior;
}

+ (instancetype)limitAttachmentWithItem:(id<UIDynamicItem>)item1 offsetFromCenter:(UIOffset)offset1 attachedToItem:(id<UIDynamicItem>)item2 offsetFromCenter:(UIOffset)offset2 {
    UIAttachmentBehavior *behavior = [[self alloc] initWithItem:item1 offsetFromCenter:offset1 attachedToItem:item2 offsetFromCenter:offset2];
    [behavior _compatSetStyle:UIAttachmentStyleLimit axis:CGVectorMake(1, 0) anchor:CGPointZero];
    return behavior;
}

+ (instancetype)fixedAttachmentWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2 attachmentAnchor:(CGPoint)point {
    UIAttachmentBehavior *behavior = [[self alloc] initWithItem:item1 attachedToItem:item2];
    [behavior _compatSetStyle:UIAttachmentStyleFixed axis:CGVectorMake(1, 0) anchor:point];
    return behavior;
}

+ (instancetype)pinAttachmentWithItem:(id<UIDynamicItem>)item1 attachedToItem:(id<UIDynamicItem>)item2 attachmentAnchor:(CGPoint)point {
    UIAttachmentBehavior *behavior = [[self alloc] initWithItem:item1 attachedToItem:item2];
    [behavior _compatSetStyle:UIAttachmentStylePin axis:CGVectorMake(1, 0) anchor:point];
    return behavior;
}

@end

NS_ASSUME_NONNULL_END

#import <QuartzCore/CALayer.h>
#import <QuartzCore/CABackdropLayer.h>

NS_ASSUME_NONNULL_BEGIN

/// The values that layers show at one moment. A drawing that goes over a tree
/// more than once takes them from here, so that an animation that is running
/// does not move the layers between one time and the next. Not part of the SDK.
NS_SWIFT_NAME(CALayerMoment)
@interface _CACompatLayerMoment : NSObject

/// A moment that begins with the first layer asked for.
+ (instancetype)moment NS_SWIFT_NAME(now());
/// What a layer shows: its presentation layer, made when first asked for, and
/// the same one each time after.
- (CALayer *)shownLayerForLayer:(CALayer *)layer NS_SWIFT_NAME(shown(_:));

@end

/// Shows layers with filters while a layer tree is drawn into a context: what
/// is behind a backdrop layer, and content that is filtered or vibrant. It is
/// for what draws a tree by itself, as UIKit does; `renderInContext:` has one
/// of its own. Not part of the SDK.
NS_SWIFT_NAME(CABackdropScene)
@interface _CACompatBackdropScene : NSObject

/// A scene for a drawing about to begin, or nil when no layer of the tree
/// needs one. `draw` draws the tree again, into a context set up as the first
/// one is, telling the scene of each layer it enters and leaves.
+ (nullable instancetype)beginWithRoot:(CALayer *)root
                                context:(CGContextRef)context
                                   draw:(void (^)(CGContextRef context, _CACompatBackdropScene *scene))draw NS_SWIFT_NAME(begin(root:context:draw:));
/// Whether the drawing has come to its end, so that what follows is left out.
@property (readonly) BOOL hasEnded;
/// Told of each layer about to be drawn, by its model, and of which copy of it
/// this is where a replicator shows several. No when the drawing ends there:
/// the layer is not drawn, and not left either. Else `leaveLayer` follows.
- (BOOL)enterLayer:(CALayer *)layer instance:(NSInteger)instance NS_SWIFT_NAME(enter(_:instance:));
/// Told when the layer entered last, and what is in it, is drawn.
- (void)leaveLayer NS_SWIFT_NAME(leave());
/// Whether the drawing ends inside the layer entered last. Its opacity,
/// shadow, mask and compositing filter are then left out.
@property (readonly) BOOL leadsToEnd;
/// Draws what is behind a backdrop layer through its filters, with its
/// background color, inside an outline. No when it has no filters, and shows
/// as other layers do.
- (BOOL)drawBackdropOfLayer:(CABackdropLayer *)layer
                      model:(CALayer *)model
                    outline:(CGPathRef)outline
                  inContext:(CGContextRef)context NS_SWIFT_NAME(drawBackdrop(of:model:outline:in:));
/// Draws a layer and what is in it through its filters; `content` draws them
/// without. No when it has no filters and is still to be drawn.
- (BOOL)drawLayer:(CALayer *)layer
            model:(CALayer *)model
        inContext:(CGContextRef)context
          content:(NS_NOESCAPE void (^)(CGContextRef context))content NS_SWIFT_NAME(draw(_:model:in:content:));

@end

NS_ASSUME_NONNULL_END

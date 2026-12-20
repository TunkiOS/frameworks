#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer that shows the layer tree of a context, found by its id, as a
/// browser shows what another process draws. It keeps the id and the
/// settings it is given.
@interface CALayerHost : CALayer

/// The id of the context shown.
@property uint32_t contextId;
/// Whether the layer takes the security of the context it shows.
@property BOOL inheritsSecurity;
/// Whether the shown layers keep their flip.
@property BOOL preservesFlip;
/// Whether the shown context is resized with the layer.
@property BOOL resizesHostedContext;
/// Whether the shown layers are drawn off the main thread.
@property BOOL rendersAsynchronously;
/// Whether the layer is kept apart from capture.
@property BOOL sequestered;
/// How the shown context is placed in the layer.
@property (nullable, copy) NSString *hostedContextGravity;
/// A token for the host; none.
@property (nullable, readonly) id hostingToken;

@end

NS_ASSUME_NONNULL_END

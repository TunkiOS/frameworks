#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer that only groups sublayers, which keep their positions in one
/// three-dimensional space instead of being flattened into the group.
@interface CATransformLayer : CALayer
@end

NS_ASSUME_NONNULL_END

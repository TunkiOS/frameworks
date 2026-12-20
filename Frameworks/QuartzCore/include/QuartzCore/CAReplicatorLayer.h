#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer that shows its sublayers several times over, each copy
/// transformed, delayed and tinted a step further than the last. This
/// class keeps the settings; nothing is copied or drawn.
API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1))
@interface CAReplicatorLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// How many copies there are, the original included; 1 at first.
@property NSInteger instanceCount;
/// Whether the copies keep their depth relative to one another.
@property BOOL preservesDepth;
/// The time by which each copy's animations start after the one before.
@property CFTimeInterval instanceDelay;
/// The transform applied once more for each copy, about the layer's anchor point; the identity at first.
@property CATransform3D instanceTransform;
/// The color the first copy is multiplied by; opaque white at first.
@property (nullable) CGColorRef instanceColor;
/// How much the red component changes from one copy to the next.
@property float instanceRedOffset;
/// How much the green component changes from one copy to the next.
@property float instanceGreenOffset;
/// How much the blue component changes from one copy to the next.
@property float instanceBlueOffset;
/// How much the alpha component changes from one copy to the next.
@property float instanceAlphaOffset;

@end

NS_ASSUME_NONNULL_END

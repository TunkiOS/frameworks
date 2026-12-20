#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer that an OpenGL ES context draws into. This class keeps the
/// drawable's properties; there is no context to draw with.
@interface CAEAGLLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// How the drawable is made, as a dictionary of keys such as the retained
/// backing and the color format; none at first.
@property (nullable, copy) NSDictionary<NSString *, id> *drawableProperties;

@end

NS_ASSUME_NONNULL_END

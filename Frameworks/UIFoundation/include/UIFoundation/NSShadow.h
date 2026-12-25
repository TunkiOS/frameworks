#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// A drop shadow: an offset, a blur radius and a color. The color is the
/// process's kind, an `NSColor` under AppKit and a `UIColor` under UIKit.
@interface NSShadow : NSObject <NSCopying, NSSecureCoding>
/// A shadow with no offset and no blur, in black at a third of full opacity.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a shadow from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// How far the shadow lies from the shape, in points.
@property (nonatomic) CGSize shadowOffset;
/// How far the shadow's edge is blurred, in points.
@property (nonatomic) CGFloat shadowBlurRadius;
/// The shadow's color, or nil for none.
@property (nullable, copy, nonatomic) id shadowColor;
/// Makes the shadow the current AppKit graphics context's, for what is drawn until its state is restored.
- (void)set;
@end

NS_ASSUME_NONNULL_END

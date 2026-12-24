#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSColor.h>

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// A drop shadow: an offset, a blur radius and a color, applied to what is drawn after it is set.
@interface NSShadow : NSObject <NSCopying, NSSecureCoding>

/// Makes a shadow with no offset or blur and a black of one third opacity.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a shadow from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// How far the shadow lies from the shape, in points.
@property CGSize shadowOffset;
/// How far the shadow's edge is blurred, in points.
@property CGFloat shadowBlurRadius;
/// The shadow's color; nil leaves a context with no shadow color.
@property (nullable, copy) NSColor *shadowColor API_UNAVAILABLE(macCatalyst);

/// Makes the shadow the current context's, for what is drawn from now on until the graphics state is restored.
- (void)set;

@end

#endif

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>

@class NSBezierPath;

NS_ASSUME_NONNULL_BEGIN

/// Drawing with a transform.
@interface NSAffineTransform (NSAppKitAdditions)
/// A copy of the path with its points transformed.
- (NSBezierPath *)transformBezierPath:(NSBezierPath *)path;
/// Makes the transform the current context's transform.
- (void)set;
/// Applies the transform to what the current context draws next.
- (void)concat;
@end

NS_ASSUME_NONNULL_END

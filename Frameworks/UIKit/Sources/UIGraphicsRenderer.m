#import <UIKit/UIGraphicsRenderer.h>

// The base of the renderers. It keeps nothing of its own; each kind of
// renderer holds its bounds and format.
@implementation UIGraphicsRenderer
- (instancetype)initWithBounds:(CGRect)bounds {
    return [self initWithBounds:bounds format:[UIGraphicsRendererFormat defaultFormat]];
}

- (instancetype)initWithBounds:(CGRect)bounds format:(UIGraphicsRendererFormat *)format {
    return [super init];
}
@end

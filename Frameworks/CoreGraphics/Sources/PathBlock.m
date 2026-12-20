#import <CoreGraphics/CGPath.h>

static void applyPathBlock(void *info, const CGPathElement *element) {
    CGPathApplyBlock block = (__bridge CGPathApplyBlock)info;
    block(element);
}

void CGPathApplyWithBlock(CGPathRef path, CGPathApplyBlock block) {
    CGPathApply(path, (__bridge void *)block, applyPathBlock);
}

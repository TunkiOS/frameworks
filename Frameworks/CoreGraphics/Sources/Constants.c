#include <CoreGraphics/CGAffineTransform.h>

const CGAffineTransform CGAffineTransformIdentity = {1, 0, 0, 1, 0, 0};

const CGPoint CGPointZero = {0, 0};
const CGSize CGSizeZero = {0, 0};
const CGRect CGRectZero = {{0, 0}, {0, 0}};
const CGRect CGRectNull = {{__builtin_inf(), __builtin_inf()}, {0, 0}};
const CGRect CGRectInfinite = {{-CGFLOAT_MAX / 2, -CGFLOAT_MAX / 2}, {CGFLOAT_MAX, CGFLOAT_MAX}};

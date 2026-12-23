// Shapes, which are rectangles of whole pixels here.
#import "Internal.h"

CGRect CIFXWhole(CGRect rect) { return CGRectIsInfinite(rect) || CGRectIsEmpty(rect) ? rect : CGRectIntegral(rect); }

@implementation CIFilterShape

static CGRect Bounds(CIFilterShape *shape) { return *(CGRect *)shape->_priv; }

static id Shape(CIFilterShape *shape, CGRect rect) {
    CIFilterShape *made = [shape.class alloc];
    made = [made initWithRect:rect];
    return made;
}

+ (instancetype)shapeWithRect:(CGRect)r { return [[self alloc] initWithRect:r]; }

- (instancetype)initWithRect:(CGRect)r {
    if ((self = [super init])) {
        _priv = malloc(sizeof(CGRect));
        *(CGRect *)_priv = CIFXWhole(r);
    }
    return self;
}

- (instancetype)init { return [self initWithRect:CGRectZero]; }
- (void)dealloc { free(_priv); }

- (CIFilterShape *)transformBy:(CGAffineTransform)m interior:(BOOL)flag {
    CGRect rect = Bounds(self);
    if (CGRectIsInfinite(rect) || CGRectIsEmpty(rect)) return self;
    rect = CGRectApplyAffineTransform(rect, m);
    if (!flag) return Shape(self, rect);
    // Only the pixels that are wholly inside.
    CGFloat left = ceil(CGRectGetMinX(rect)), bottom = ceil(CGRectGetMinY(rect));
    return Shape(self, CGRectMake(left, bottom, MAX(0, floor(CGRectGetMaxX(rect)) - left), MAX(0, floor(CGRectGetMaxY(rect)) - bottom)));
}

- (CIFilterShape *)insetByX:(int)dx Y:(int)dy { return CGRectIsInfinite(Bounds(self)) ? self : Shape(self, CGRectInset(Bounds(self), dx, dy)); }
- (CIFilterShape *)unionWith:(CIFilterShape *)s2 { return [self unionWithRect:s2.extent]; }
- (CIFilterShape *)unionWithRect:(CGRect)r { return Shape(self, CGRectUnion(Bounds(self), CIFXWhole(r))); }
- (CIFilterShape *)intersectWith:(CIFilterShape *)s2 { return [self intersectWithRect:s2.extent]; }
- (CIFilterShape *)intersectWithRect:(CGRect)r { return Shape(self, CGRectIntersection(Bounds(self), CIFXWhole(r))); }
- (CGRect)extent { return Bounds(self); }
- (id)copyWithZone:(NSZone *)zone { return self; }

- (NSString *)description {
    CGRect r = Bounds(self);
    return [NSString stringWithFormat:@"<CIFilterShape: %p extent [%g %g %g %g]>", self, r.origin.x, r.origin.y, r.size.width, r.size.height];
}

@end

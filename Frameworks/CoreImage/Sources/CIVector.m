// Vectors: up to four numbers in the object, more in memory of its own.
#import "Internal.h"

@implementation CIVector

static id Numbers(CIVector *vector, NSArray<NSNumber *> *numbers) {
    CGFloat values[numbers.count + 1];
    for (NSUInteger i = 0; i < numbers.count; i++) values[i] = numbers[i].doubleValue;
    return [vector initWithValues:values count:numbers.count];
}

+ (instancetype)vectorWithValues:(const CGFloat *)values count:(size_t)count { return [[self alloc] initWithValues:values count:count]; }
+ (instancetype)vectorWithX:(CGFloat)x { return [[self alloc] initWithX:x]; }
+ (instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y { return [[self alloc] initWithX:x Y:y]; }
+ (instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z { return [[self alloc] initWithX:x Y:y Z:z]; }
+ (instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z W:(CGFloat)w { return [[self alloc] initWithX:x Y:y Z:z W:w]; }
+ (instancetype)vectorWithCGPoint:(CGPoint)p { return [[self alloc] initWithCGPoint:p]; }
+ (instancetype)vectorWithCGRect:(CGRect)r { return [[self alloc] initWithCGRect:r]; }
+ (instancetype)vectorWithCGAffineTransform:(CGAffineTransform)t { return [[self alloc] initWithCGAffineTransform:t]; }
+ (instancetype)vectorWithString:(NSString *)representation { return [[self alloc] initWithString:representation]; }

- (instancetype)initWithValues:(const CGFloat *)values count:(size_t)count {
    if ((self = [super init])) {
        _count = count;
        CGFloat *to = _u.vec;
        if (count > 4) to = _u.ptr = calloc(count, sizeof(CGFloat));
        if (values && count) memcpy(to, values, count * sizeof(CGFloat));
    }
    return self;
}

- (instancetype)init { return [self initWithValues:(CGFloat[]){ 0 } count:0]; }
- (instancetype)initWithX:(CGFloat)x { return [self initWithValues:&x count:1]; }
- (instancetype)initWithX:(CGFloat)x Y:(CGFloat)y { return [self initWithValues:(CGFloat[]){ x, y } count:2]; }
- (instancetype)initWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z { return [self initWithValues:(CGFloat[]){ x, y, z } count:3]; }
- (instancetype)initWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z W:(CGFloat)w { return [self initWithValues:(CGFloat[]){ x, y, z, w } count:4]; }
- (instancetype)initWithCGPoint:(CGPoint)p { return [self initWithX:p.x Y:p.y]; }
- (instancetype)initWithCGRect:(CGRect)r { return [self initWithX:r.origin.x Y:r.origin.y Z:r.size.width W:r.size.height]; }
- (instancetype)initWithCGAffineTransform:(CGAffineTransform)t { return [self initWithValues:(CGFloat[]){ t.a, t.b, t.c, t.d, t.tx, t.ty } count:6]; }
- (instancetype)initWithString:(NSString *)representation { return Numbers(self, [CIFXText numbers:representation ?: @""]); }

- (void)dealloc { if (_count > 4) free(_u.ptr); }

static const CGFloat *Values(CIVector *vector) { return vector->_count > 4 ? vector->_u.ptr : vector->_u.vec; }

- (CGFloat)valueAtIndex:(size_t)index { return index < _count ? Values(self)[index] : 0; }
- (size_t)count { return _count; }
- (CGFloat)X { return [self valueAtIndex:0]; }
- (CGFloat)Y { return [self valueAtIndex:1]; }
- (CGFloat)Z { return [self valueAtIndex:2]; }
- (CGFloat)W { return [self valueAtIndex:3]; }
- (CGPoint)CGPointValue { return CGPointMake(self.X, self.Y); }
- (CGRect)CGRectValue { return CGRectMake(self.X, self.Y, self.Z, self.W); }

- (CGAffineTransform)CGAffineTransformValue {
    return CGAffineTransformMake(self.X, self.Y, self.Z, self.W, [self valueAtIndex:4], [self valueAtIndex:5]);
}

static NSArray<NSNumber *> *List(CIVector *vector) {
    NSMutableArray *list = [NSMutableArray array];
    for (size_t i = 0; i < vector->_count; i++) [list addObject:@(Values(vector)[i])];
    return list;
}

- (NSString *)stringRepresentation { return [NSString stringWithFormat:@"[%@]", [CIFXText join:List(self)]]; }
- (NSString *)description { return self.stringRepresentation; }
- (NSUInteger)hash { return List(self).firstObject.hash ^ _count; }

- (BOOL)isEqual:(id)object {
    if (object == self) return YES;
    return [object isKindOfClass:CIVector.class] && [List(self) isEqualToArray:List(object)];
}

- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:List(self) forKey:@"values"]; }

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSArray *values = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, NSNumber.class, nil] forKey:@"values"];
    for (id value in values) if (![value isKindOfClass:NSNumber.class]) return nil;
    return Numbers(self, values);
}

@end

#import <UIKit/NSValue+UIGeometry.h>

// A geometry value is its bytes with the type's encoding. Reading asks
// Foundation for exactly the type's size, so a value of another size raises,
// and one of the same size is read as the asked-for type.

#define UIKIT_BOX(value, type) [NSValue valueWithBytes:&(value) objCType:@encode(type)]
#define UIKIT_UNBOX(type) { type result; [self getValue:&result size:sizeof result]; return result; }

@implementation NSValue (NSValueUIGeometryExtensions)

+ (NSValue *)valueWithCGPoint:(CGPoint)point { return UIKIT_BOX(point, CGPoint); }
+ (NSValue *)valueWithCGVector:(CGVector)vector { return UIKIT_BOX(vector, CGVector); }
+ (NSValue *)valueWithCGSize:(CGSize)size { return UIKIT_BOX(size, CGSize); }
+ (NSValue *)valueWithCGRect:(CGRect)rect { return UIKIT_BOX(rect, CGRect); }
+ (NSValue *)valueWithCGAffineTransform:(CGAffineTransform)transform { return UIKIT_BOX(transform, CGAffineTransform); }
+ (NSValue *)valueWithUIEdgeInsets:(UIEdgeInsets)insets { return UIKIT_BOX(insets, UIEdgeInsets); }
+ (NSValue *)valueWithDirectionalEdgeInsets:(NSDirectionalEdgeInsets)insets { return UIKIT_BOX(insets, NSDirectionalEdgeInsets); }
+ (NSValue *)valueWithUIOffset:(UIOffset)offset { return UIKIT_BOX(offset, UIOffset); }

- (CGPoint)CGPointValue UIKIT_UNBOX(CGPoint)
- (CGVector)CGVectorValue UIKIT_UNBOX(CGVector)
- (CGSize)CGSizeValue UIKIT_UNBOX(CGSize)
- (CGRect)CGRectValue UIKIT_UNBOX(CGRect)
- (CGAffineTransform)CGAffineTransformValue UIKIT_UNBOX(CGAffineTransform)
- (UIEdgeInsets)UIEdgeInsetsValue UIKIT_UNBOX(UIEdgeInsets)
- (NSDirectionalEdgeInsets)directionalEdgeInsetsValue UIKIT_UNBOX(NSDirectionalEdgeInsets)
- (UIOffset)UIOffsetValue UIKIT_UNBOX(UIOffset)

@end

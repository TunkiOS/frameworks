#import <UIKit/UIGeometryKeyedCoding.h>

// Geometry is archived as its string form; reading takes the string back
// apart, and anything that is not a string reads as the type's zero.

static NSString *_Nullable UIKitGeometryString(NSCoder *coder, NSString *key) {
    id value = [coder decodeObjectOfClass:[NSString class] forKey:key];
    return [value isKindOfClass:[NSString class]] ? value : nil;
}

@implementation NSCoder (UIGeometryKeyedCoding)

- (void)encodeCGPoint:(CGPoint)point forKey:(NSString *)key { [self encodeObject:NSStringFromCGPoint(point) forKey:key]; }
- (void)encodeCGVector:(CGVector)vector forKey:(NSString *)key { [self encodeObject:NSStringFromCGVector(vector) forKey:key]; }
- (void)encodeCGSize:(CGSize)size forKey:(NSString *)key { [self encodeObject:NSStringFromCGSize(size) forKey:key]; }
- (void)encodeCGRect:(CGRect)rect forKey:(NSString *)key { [self encodeObject:NSStringFromCGRect(rect) forKey:key]; }
- (void)encodeCGAffineTransform:(CGAffineTransform)transform forKey:(NSString *)key { [self encodeObject:NSStringFromCGAffineTransform(transform) forKey:key]; }
- (void)encodeUIEdgeInsets:(UIEdgeInsets)insets forKey:(NSString *)key { [self encodeObject:NSStringFromUIEdgeInsets(insets) forKey:key]; }
- (void)encodeDirectionalEdgeInsets:(NSDirectionalEdgeInsets)insets forKey:(NSString *)key { [self encodeObject:NSStringFromDirectionalEdgeInsets(insets) forKey:key]; }
- (void)encodeUIOffset:(UIOffset)offset forKey:(NSString *)key { [self encodeObject:NSStringFromUIOffset(offset) forKey:key]; }

- (CGPoint)decodeCGPointForKey:(NSString *)key { return CGPointFromString(UIKitGeometryString(self, key)); }
- (CGVector)decodeCGVectorForKey:(NSString *)key { return CGVectorFromString(UIKitGeometryString(self, key)); }
- (CGSize)decodeCGSizeForKey:(NSString *)key { return CGSizeFromString(UIKitGeometryString(self, key)); }
- (CGRect)decodeCGRectForKey:(NSString *)key { return CGRectFromString(UIKitGeometryString(self, key)); }
- (CGAffineTransform)decodeCGAffineTransformForKey:(NSString *)key { return CGAffineTransformFromString(UIKitGeometryString(self, key)); }
- (UIEdgeInsets)decodeUIEdgeInsetsForKey:(NSString *)key { return UIEdgeInsetsFromString(UIKitGeometryString(self, key)); }
- (NSDirectionalEdgeInsets)decodeDirectionalEdgeInsetsForKey:(NSString *)key { return NSDirectionalEdgeInsetsFromString(UIKitGeometryString(self, key)); }
- (UIOffset)decodeUIOffsetForKey:(NSString *)key { return UIOffsetFromString(UIKitGeometryString(self, key)); }

@end

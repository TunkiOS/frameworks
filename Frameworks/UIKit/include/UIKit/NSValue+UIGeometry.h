#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

/// Boxing of the geometry types in values. Each value records its type's
/// encoding; reading one back copies its bytes and raises an exception when
/// the value holds a different number of bytes than the type asked for.
@interface NSValue (NSValueUIGeometryExtensions)
/// A value holding a point.
+ (NSValue *)valueWithCGPoint:(CGPoint)point;
/// A value holding a vector.
+ (NSValue *)valueWithCGVector:(CGVector)vector;
/// A value holding a size.
+ (NSValue *)valueWithCGSize:(CGSize)size;
/// A value holding a rectangle.
+ (NSValue *)valueWithCGRect:(CGRect)rect;
/// A value holding an affine transform.
+ (NSValue *)valueWithCGAffineTransform:(CGAffineTransform)transform;
/// A value holding edge insets.
+ (NSValue *)valueWithUIEdgeInsets:(UIEdgeInsets)insets;
/// A value holding directional edge insets.
+ (NSValue *)valueWithDirectionalEdgeInsets:(NSDirectionalEdgeInsets)insets API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// A value holding an offset.
+ (NSValue *)valueWithUIOffset:(UIOffset)offset API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// The point the value holds.
@property (nonatomic, readonly) CGPoint CGPointValue;
/// The vector the value holds.
@property (nonatomic, readonly) CGVector CGVectorValue;
/// The size the value holds.
@property (nonatomic, readonly) CGSize CGSizeValue;
/// The rectangle the value holds.
@property (nonatomic, readonly) CGRect CGRectValue;
/// The affine transform the value holds.
@property (nonatomic, readonly) CGAffineTransform CGAffineTransformValue;
/// The edge insets the value holds.
@property (nonatomic, readonly) UIEdgeInsets UIEdgeInsetsValue;
/// The directional edge insets the value holds.
@property (nonatomic, readonly) NSDirectionalEdgeInsets directionalEdgeInsetsValue API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// The offset the value holds.
@property (nonatomic, readonly) UIOffset UIOffsetValue API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END

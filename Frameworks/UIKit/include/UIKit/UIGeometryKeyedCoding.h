#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

/// Geometry in keyed archives, kept as the strings NSStringFromCGPoint and
/// its kin give.
@interface NSCoder (UIGeometryKeyedCoding)
/// Writes a point.
- (void)encodeCGPoint:(CGPoint)point forKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Writes a vector.
- (void)encodeCGVector:(CGVector)vector forKey:(NSString *)key API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Writes a size.
- (void)encodeCGSize:(CGSize)size forKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Writes a rectangle.
- (void)encodeCGRect:(CGRect)rect forKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Writes an affine transform.
- (void)encodeCGAffineTransform:(CGAffineTransform)transform forKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Writes edge insets.
- (void)encodeUIEdgeInsets:(UIEdgeInsets)insets forKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Writes directional edge insets.
- (void)encodeDirectionalEdgeInsets:(NSDirectionalEdgeInsets)insets forKey:(NSString *)key API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// Writes an offset.
- (void)encodeUIOffset:(UIOffset)offset forKey:(NSString *)key API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// Reads a point; zero when the key holds none.
- (CGPoint)decodeCGPointForKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Reads a vector; zero when the key holds none.
- (CGVector)decodeCGVectorForKey:(NSString *)key API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Reads a size; zero when the key holds none.
- (CGSize)decodeCGSizeForKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Reads a rectangle; zero when the key holds none.
- (CGRect)decodeCGRectForKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Reads an affine transform; the identity when the key holds none.
- (CGAffineTransform)decodeCGAffineTransformForKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Reads edge insets; zero when the key holds none.
- (UIEdgeInsets)decodeUIEdgeInsetsForKey:(NSString *)key API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Reads directional edge insets; zero when the key holds none.
- (NSDirectionalEdgeInsets)decodeDirectionalEdgeInsetsForKey:(NSString *)key API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// Reads an offset; zero when the key holds none.
- (UIOffset)decodeUIOffsetForKey:(NSString *)key API_AVAILABLE(ios(5.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END

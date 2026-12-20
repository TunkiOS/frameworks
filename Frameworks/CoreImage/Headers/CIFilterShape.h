#import <Foundation/Foundation.h>
#import <CoreImage/CoreImageDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The area an image or filter defines, kept as a rectangle: shapes here are
/// the smallest rectangle that holds the area, so a union or intersection of
/// shapes is the union or intersection of those rectangles.
@interface CIFilterShape : NSObject <NSCopying>

/// Makes the shape of a rectangle.
+ (instancetype)shapeWithRect:(CGRect)r;
/// Makes the shape of a rectangle.
- (instancetype)initWithRect:(CGRect)r;
/// The shape moved by a transform; `flag` asks for the interior, which for a rectangle makes no difference.
- (CIFilterShape *)transformBy:(CGAffineTransform)m interior:(BOOL)flag NS_SWIFT_NAME(transform(by:interior:));
/// The shape shrunk by `dx` on the left and right and `dy` on the top and bottom.
- (CIFilterShape *)insetByX:(int)dx Y:(int)dy NS_SWIFT_NAME(insetBy(x:y:));
/// The shape that holds this and another.
- (CIFilterShape *)unionWith:(CIFilterShape *)s2 NS_SWIFT_NAME(union(with:));
/// The shape that holds this and a rectangle.
- (CIFilterShape *)unionWithRect:(CGRect)r NS_SWIFT_NAME(union(with:));
/// The area both shapes cover.
- (CIFilterShape *)intersectWith:(CIFilterShape *)s2 NS_SWIFT_NAME(intersect(with:));
/// The area this shape and a rectangle cover.
- (CIFilterShape *)intersectWithRect:(CGRect)r NS_SWIFT_NAME(intersect(with:));
/// The rectangle that holds the shape.
@property (readonly) CGRect extent;

@end

NS_ASSUME_NONNULL_END

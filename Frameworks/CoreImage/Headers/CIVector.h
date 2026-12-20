#import <CoreImage/CoreImageDefines.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// An immutable list of numbers: a point, a size, a rectangle, a transform
/// or the weights of a color matrix, as a filter takes them. A vector of
/// any length can be made; the accessors for X, Y, Z and W read the first
/// four values and give 0 for one that is not there.
NS_SWIFT_SENDABLE
@interface CIVector : NSObject <NSSecureCoding, NSCopying>

/// Makes a vector of the first `count` numbers at `values`.
+ (instancetype)vectorWithValues:(const CGFloat *)values count:(size_t)count NS_SWIFT_NAME(vector(values:count:));
/// Makes a vector of one number.
+ (instancetype)vectorWithX:(CGFloat)x NS_SWIFT_NAME(vector(x:));
/// Makes a vector of two numbers.
+ (instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y NS_SWIFT_NAME(vector(x:y:));
/// Makes a vector of three numbers.
+ (instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z NS_SWIFT_NAME(vector(x:y:z:));
/// Makes a vector of four numbers.
+ (instancetype)vectorWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z W:(CGFloat)w NS_SWIFT_NAME(vector(x:y:z:w:));
/// Makes a vector of two numbers from a point.
+ (instancetype)vectorWithCGPoint:(CGPoint)p NS_SWIFT_NAME(vector(cgPoint:));
/// Makes a vector of four numbers from a rectangle: x, y, width and height.
+ (instancetype)vectorWithCGRect:(CGRect)r NS_SWIFT_NAME(vector(cgRect:));
/// Makes a vector of six numbers from an affine transform: a, b, c, d, tx and ty.
+ (instancetype)vectorWithCGAffineTransform:(CGAffineTransform)t NS_SWIFT_NAME(vector(cgAffineTransform:));
/// Makes a vector from text such as "[1 2 3]". Words that are not numbers are skipped, so text with none gives an empty vector.
+ (instancetype)vectorWithString:(NSString *)representation NS_SWIFT_NAME(vector(string:));

/// Makes a vector of the first `count` numbers at `values`.
- (instancetype)initWithValues:(const CGFloat *)values count:(size_t)count NS_DESIGNATED_INITIALIZER;
/// Makes a vector of one number.
- (instancetype)initWithX:(CGFloat)x;
/// Makes a vector of two numbers.
- (instancetype)initWithX:(CGFloat)x Y:(CGFloat)y;
/// Makes a vector of three numbers.
- (instancetype)initWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z;
/// Makes a vector of four numbers.
- (instancetype)initWithX:(CGFloat)x Y:(CGFloat)y Z:(CGFloat)z W:(CGFloat)w;
/// Makes a vector of two numbers from a point.
- (instancetype)initWithCGPoint:(CGPoint)p;
/// Makes a vector of four numbers from a rectangle: x, y, width and height.
- (instancetype)initWithCGRect:(CGRect)r;
/// Makes a vector of six numbers from an affine transform: a, b, c, d, tx and ty.
- (instancetype)initWithCGAffineTransform:(CGAffineTransform)t;
/// Makes a vector from text such as "[1 2 3]". Words that are not numbers are skipped, so text with none gives an empty vector.
- (instancetype)initWithString:(NSString *)representation;

/// The number at an index; 0 for an index past the end.
- (CGFloat)valueAtIndex:(size_t)index;
/// How many numbers the vector holds.
@property (readonly) size_t count;
/// The first number, or 0.
@property (readonly) CGFloat X;
/// The second number, or 0.
@property (readonly) CGFloat Y;
/// The third number, or 0.
@property (readonly) CGFloat Z;
/// The fourth number, or 0.
@property (readonly) CGFloat W;
/// The first two numbers as a point.
@property (readonly) CGPoint CGPointValue;
/// The first four numbers as a rectangle: x, y, width and height.
@property (readonly) CGRect CGRectValue;
/// The first six numbers as an affine transform: a, b, c, d, tx and ty.
@property (readonly) CGAffineTransform CGAffineTransformValue;
/// The numbers as text in brackets, such as "[1 2 3]"; whole numbers have no fraction.
@property (readonly) NSString *stringRepresentation;

@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// Distances to pull in, or push out, each side of a rectangle.
typedef struct UIEdgeInsets {
    CGFloat top, left, bottom, right;
} UIEdgeInsets;

/// The insets of no distance on any side.
extern const UIEdgeInsets UIEdgeInsetsZero NS_SWIFT_NAME(UIEdgeInsets.zero);

/// Makes insets from the four distances.
static inline UIEdgeInsets UIEdgeInsetsMake(CGFloat top, CGFloat left, CGFloat bottom, CGFloat right) {
    UIEdgeInsets insets = {top, left, bottom, right};
    return insets;
}

/// The rectangle with each side moved in by its inset (out for a negative one).
static inline CGRect UIEdgeInsetsInsetRect(CGRect rect, UIEdgeInsets insets) {
    rect.origin.x += insets.left;
    rect.origin.y += insets.top;
    rect.size.width -= insets.left + insets.right;
    rect.size.height -= insets.top + insets.bottom;
    return rect;
}

/// Whether all four distances are equal.
static inline BOOL UIEdgeInsetsEqualToEdgeInsets(UIEdgeInsets a, UIEdgeInsets b) {
    return a.top == b.top && a.left == b.left && a.bottom == b.bottom && a.right == b.right;
}

/// Distances for each side of a rectangle in a layout whose leading and trailing sides follow the reading direction.
typedef struct NSDirectionalEdgeInsets {
    CGFloat top, leading, bottom, trailing;
} NSDirectionalEdgeInsets;

/// Directional insets of no distance on any side.
extern const NSDirectionalEdgeInsets NSDirectionalEdgeInsetsZero NS_SWIFT_NAME(NSDirectionalEdgeInsets.zero) API_AVAILABLE(ios(11.0), macCatalyst(13.1));

/// Makes directional insets from the four distances.
static inline NSDirectionalEdgeInsets NSDirectionalEdgeInsetsMake(CGFloat top, CGFloat leading, CGFloat bottom, CGFloat trailing) API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0)) {
    NSDirectionalEdgeInsets insets = {top, leading, bottom, trailing};
    return insets;
}

/// Whether all four distances are equal.
static inline BOOL NSDirectionalEdgeInsetsEqualToDirectionalEdgeInsets(NSDirectionalEdgeInsets a, NSDirectionalEdgeInsets b) API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0)) {
    return a.top == b.top && a.leading == b.leading && a.bottom == b.bottom && a.trailing == b.trailing;
}

/// A shift of something by a horizontal and a vertical distance.
typedef struct UIOffset {
    CGFloat horizontal, vertical;
} UIOffset;

/// The offset that moves nothing.
extern const UIOffset UIOffsetZero NS_SWIFT_NAME(UIOffset.zero);

/// Makes an offset from its two distances.
static inline UIOffset UIOffsetMake(CGFloat horizontal, CGFloat vertical) {
    UIOffset offset = {horizontal, vertical};
    return offset;
}

/// Whether both distances are equal.
static inline BOOL UIOffsetEqualToOffset(UIOffset a, UIOffset b) {
    return a.horizontal == b.horizontal && a.vertical == b.vertical;
}

/// A closed range of numbers.
typedef struct {
    CGFloat minimum, maximum;
} UIFloatRange;

/// The range from zero to zero.
extern const UIFloatRange UIFloatRangeZero NS_SWIFT_NAME(UIFloatRange.zero) API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// The range from negative to positive infinity.
extern const UIFloatRange UIFloatRangeInfinite NS_SWIFT_NAME(UIFloatRange.infinite) API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// Makes a range from its ends.
static inline UIFloatRange UIFloatRangeMake(CGFloat minimum, CGFloat maximum) {
    UIFloatRange range = {minimum, maximum};
    return range;
}

/// Whether both ends are equal.
static inline BOOL UIFloatRangeIsEqualToRange(UIFloatRange a, UIFloatRange b) {
    return a.minimum == b.minimum && a.maximum == b.maximum;
}

/// Whether the range reaches from negative to positive infinity.
extern BOOL UIFloatRangeIsInfinite(UIFloatRange range) API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// A spot around a pointer, given by a distance from it and an angle in radians clockwise from the top.
typedef struct {
    CGFloat offset, angle;
} UIPointerAccessoryPosition;

/// The text forms of the geometry types, as `{x, y}`, `{{x, y}, {width, height}}` and `[a, b, c, d, tx, ty]`.
/// Numbers are written with enough digits to read back exactly. A point as `{x, y}`.
extern NSString *NSStringFromCGPoint(CGPoint point);
/// A size as `{width, height}`.
extern NSString *NSStringFromCGSize(CGSize size);
/// A rectangle as `{{x, y}, {width, height}}`.
extern NSString *NSStringFromCGRect(CGRect rect);
/// A vector as `{dx, dy}`.
extern NSString *NSStringFromCGVector(CGVector vector);
/// A transform as `[a, b, c, d, tx, ty]`.
extern NSString *NSStringFromCGAffineTransform(CGAffineTransform transform);
/// Insets as `{top, left, bottom, right}`.
extern NSString *NSStringFromUIEdgeInsets(UIEdgeInsets insets);
/// Directional insets as `{top, leading, bottom, trailing}`.
extern NSString *NSStringFromDirectionalEdgeInsets(NSDirectionalEdgeInsets insets) API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// An offset as `{horizontal, vertical}`.
extern NSString *NSStringFromUIOffset(UIOffset offset);

/// The geometry a text form describes, or the zero value (the identity for a transform) when it does not parse.
/// Extra numbers in a group are ignored. A point from `{x, y}`.
extern CGPoint CGPointFromString(NSString *string);
/// A size from `{width, height}`; zero if it does not parse.
extern CGSize CGSizeFromString(NSString *string);
/// A rectangle from `{{x, y}, {width, height}}`; zero if it does not parse.
extern CGRect CGRectFromString(NSString *string);
/// A vector from `{dx, dy}`; zero if it does not parse.
extern CGVector CGVectorFromString(NSString *string);
/// A transform from `[a, b, c, d, tx, ty]`; the identity if it does not parse.
extern CGAffineTransform CGAffineTransformFromString(NSString *string);
/// Insets from `{top, left, bottom, right}`; zero if it does not parse.
extern UIEdgeInsets UIEdgeInsetsFromString(NSString *string);
/// Directional insets from `{top, leading, bottom, trailing}`; zero if it does not parse.
extern NSDirectionalEdgeInsets NSDirectionalEdgeInsetsFromString(NSString *string) API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// An offset from `{horizontal, vertical}`; zero if it does not parse.
extern UIOffset UIOffsetFromString(NSString *string);

NS_ASSUME_NONNULL_END

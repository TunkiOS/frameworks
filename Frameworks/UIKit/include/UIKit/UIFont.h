#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// How heavy a system font is, from -1 (lightest) to 1 (heaviest); 0 is regular.
typedef CGFloat UIFontWeight NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIFont.Weight);

/// A typeface at a size. Only the description is kept (name, family, size
/// and metrics worked out from the size); nothing is rasterized from it.
NS_SWIFT_UI_ACTOR
@interface UIFont : NSObject <NSCopying>

/// Not available: use one of the class methods.
- (instancetype)init NS_UNAVAILABLE;

/// The regular system font at a size.
+ (UIFont *)systemFontOfSize:(CGFloat)fontSize;
/// The bold system font at a size.
+ (UIFont *)boldSystemFontOfSize:(CGFloat)fontSize;
/// The italic system font at a size.
+ (UIFont *)italicSystemFontOfSize:(CGFloat)fontSize;
/// The system font at a size, in the known weight nearest to the one asked
/// for.
+ (UIFont *)systemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight;
/// The system's fixed-width font at a size, in the known weight nearest to
/// the one asked for.
+ (UIFont *)monospacedSystemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight;
/// A font by its name; nil if no such font is known.
+ (nullable UIFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize NS_SWIFT_NAME(font(withName:size:));
/// The same font at another size.
- (UIFont *)fontWithSize:(CGFloat)fontSize;

/// The size of a label's text: 17 points.
@property (class, nonatomic, readonly) CGFloat labelFontSize;
/// The size of a button's text: 18 points.
@property (class, nonatomic, readonly) CGFloat buttonFontSize;
/// The size of small text: 12 points.
@property (class, nonatomic, readonly) CGFloat smallSystemFontSize;
/// The size of ordinary system text: 14 points.
@property (class, nonatomic, readonly) CGFloat systemFontSize;

/// The families of the fonts that can be named, in alphabetical order.
@property (class, nonatomic, readonly) NSArray<NSString *> *familyNames;
/// The names of the fonts in a family; empty for an unknown family.
+ (NSArray<NSString *> *)fontNamesForFamilyName:(NSString *)familyName;

/// The font's full name, as `fontWithName:size:` takes it.
@property (nonatomic, readonly, strong) NSString *fontName;
/// The name of the family the font is in.
@property (nonatomic, readonly, strong) NSString *familyName;
/// The size in points.
@property (nonatomic, readonly) CGFloat pointSize;
/// How far the tallest letters rise above the baseline; positive.
@property (nonatomic, readonly) CGFloat ascender;
/// How far the lowest letters fall below the baseline; negative.
@property (nonatomic, readonly) CGFloat descender;
/// The height of capital letters.
@property (nonatomic, readonly) CGFloat capHeight;
/// The height of small letters such as x.
@property (nonatomic, readonly) CGFloat xHeight;
/// The space added between lines.
@property (nonatomic, readonly) CGFloat leading;
/// The distance from one baseline to the next.
@property (nonatomic, readonly) CGFloat lineHeight;

@end

NS_ASSUME_NONNULL_END

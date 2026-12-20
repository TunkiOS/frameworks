#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// How heavy a system font is, from -1 (lightest) to 1 (heaviest); 0 is regular.
typedef CGFloat UIFontWeight NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UIFont.Weight);
static const UIFontWeight UIFontWeightUltraLight = -0.8;
static const UIFontWeight UIFontWeightThin = -0.6;
static const UIFontWeight UIFontWeightLight = -0.4;
static const UIFontWeight UIFontWeightRegular = 0;
static const UIFontWeight UIFontWeightMedium = 0.23;
static const UIFontWeight UIFontWeightSemibold = 0.3;
static const UIFontWeight UIFontWeightBold = 0.4;
static const UIFontWeight UIFontWeightHeavy = 0.56;
static const UIFontWeight UIFontWeightBlack = 0.62;

/// A typeface at a size. Only the description is kept (name, family, size
/// and metrics worked out from the size); nothing is rasterized from it.
NS_SWIFT_UI_ACTOR
@interface UIFont : NSObject <NSCopying>

- (instancetype)init NS_UNAVAILABLE;

/// The system font at a size, in its regular, bold or italic form, or at a weight.
+ (UIFont *)systemFontOfSize:(CGFloat)fontSize;
+ (UIFont *)boldSystemFontOfSize:(CGFloat)fontSize;
+ (UIFont *)italicSystemFontOfSize:(CGFloat)fontSize;
+ (UIFont *)systemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight;
/// The system's fixed-width font at a size and weight.
+ (UIFont *)monospacedSystemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight;
/// A font by its name; nil if no such font is known.
+ (nullable UIFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize NS_SWIFT_NAME(font(withName:size:));
/// The same font at another size.
- (UIFont *)fontWithSize:(CGFloat)fontSize;

/// The sizes the system uses for labels, buttons and small text.
@property (class, nonatomic, readonly) CGFloat labelFontSize;
@property (class, nonatomic, readonly) CGFloat buttonFontSize;
@property (class, nonatomic, readonly) CGFloat smallSystemFontSize;
@property (class, nonatomic, readonly) CGFloat systemFontSize;

/// The families of the fonts that can be named, and the font names in one.
@property (class, nonatomic, readonly) NSArray<NSString *> *familyNames;
+ (NSArray<NSString *> *)fontNamesForFamilyName:(NSString *)familyName;

/// The font's full name, as `fontWithName:size:` takes it.
@property (nonatomic, readonly) NSString *fontName;
/// The name of the family the font is in.
@property (nonatomic, readonly) NSString *familyName;
/// The size in points.
@property (nonatomic, readonly) CGFloat pointSize;
/// Distances above and below the baseline, a positive and a negative one.
@property (nonatomic, readonly) CGFloat ascender;
@property (nonatomic, readonly) CGFloat descender;
/// Heights of capital letters and of small letters such as x.
@property (nonatomic, readonly) CGFloat capHeight;
@property (nonatomic, readonly) CGFloat xHeight;
/// The space added between lines.
@property (nonatomic, readonly) CGFloat leading;
/// The distance from one baseline to the next.
@property (nonatomic, readonly) CGFloat lineHeight;

@end

NS_ASSUME_NONNULL_END

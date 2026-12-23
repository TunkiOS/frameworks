#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFontDescriptor.h>

NS_ASSUME_NONNULL_BEGIN

/// A typeface at a size. Only the description is kept (name, family, size
/// and metrics worked out from the size); nothing is rasterized from it.
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(2.0), watchos(2.0))
@interface UIFont : NSObject <NSCopying, NSSecureCoding>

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
+ (UIFont *)systemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight API_AVAILABLE(ios(8.2), watchos(2.0));
/// The system's fixed-width font at a size, in the known weight nearest to
/// the one asked for.
+ (UIFont *)monospacedSystemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight API_AVAILABLE(ios(13.0), watchos(6.0));
/// The system font at a size, weight and width.
+ (UIFont *)systemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight width:(UIFontWidth)width API_AVAILABLE(ios(16.0), watchos(9.0));
/// The system font at a size and weight, with digits all of one width.
+ (UIFont *)monospacedDigitSystemFontOfSize:(CGFloat)fontSize weight:(UIFontWeight)weight API_AVAILABLE(ios(9.0), watchos(2.0));
/// The font of a text style at the person's text size.
+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style API_AVAILABLE(ios(7.0), watchos(2.0));
/// The font of a text style at a trait collection's text size.
+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The descriptor that describes the font.
@property (nonatomic, readonly) UIFontDescriptor *fontDescriptor API_AVAILABLE(ios(7.0), watchos(2.0));
/// Reads a font from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// The same font at another size.
- (UIFont *)fontWithSize:(CGFloat)fontSize;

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
@property (nonatomic, readonly) CGFloat lineHeight API_AVAILABLE(ios(4.0), watchos(2.0));

@end

/// Fonts made from descriptors.
/// The sizes the system uses for labels, buttons and small text.
@interface UIFont (UIFontSystemFonts)
/// The size of a label's text.
@property (class, nonatomic, readonly) CGFloat labelFontSize API_UNAVAILABLE(tvos, watchos);
/// The size of a button's text.
@property (class, nonatomic, readonly) CGFloat buttonFontSize API_UNAVAILABLE(tvos, watchos);
/// The size of small text.
@property (class, nonatomic, readonly) CGFloat smallSystemFontSize API_UNAVAILABLE(tvos, watchos);
/// The size of ordinary system text.
@property (class, nonatomic, readonly) CGFloat systemFontSize API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(2.0), watchos(2.0))
@interface UIFont (UIFontDescriptorFactories)
/// A font by its name; nil if no such font is known.
+ (nullable UIFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize;
/// The font a descriptor describes, at a size, or at the descriptor's size when the size is 0.
+ (UIFont *)fontWithDescriptor:(UIFontDescriptor *)descriptor size:(CGFloat)pointSize API_AVAILABLE(ios(7.0), watchos(2.0));
@end

NS_ASSUME_NONNULL_END

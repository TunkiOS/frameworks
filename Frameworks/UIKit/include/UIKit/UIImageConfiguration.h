#pragma once
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIImage.h>
#import <UIKit/UIFontDescriptor.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection, UIColor, UIFont;

/// The traits and locale an image is to be shown with.
NS_SWIFT_NAME(UIImage.Configuration)
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UIImageConfiguration : NSObject <NSCopying, NSSecureCoding>

/// A configuration read from an archive: its symbol values. Traits and
/// locales are not archived here.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

/// The traits, if any.
@property (nonatomic, nullable, readonly) UITraitCollection *traitCollection API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// This configuration with other traits.
- (instancetype)configurationWithTraitCollection:(nullable UITraitCollection *)traitCollection API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A configuration of traits only.
+ (instancetype)configurationWithTraitCollection:(nullable UITraitCollection *)traitCollection NS_SWIFT_NAME(configuration(traitCollection:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// The locale, if any.
@property (nonatomic, nullable, readonly) NSLocale *locale API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// This configuration with another locale.
- (instancetype)configurationWithLocale:(nullable NSLocale *)locale API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A configuration of a locale only.
+ (instancetype)configurationWithLocale:(nullable NSLocale *)locale NS_SWIFT_NAME(configuration(locale:)) API_AVAILABLE(ios(17.0), macCatalyst(17.0));

/// This configuration with what the other one gives laid over it.
- (instancetype)configurationByApplyingConfiguration:(nullable UIImageConfiguration *)otherConfiguration API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// The size of a symbol beside text.
typedef NS_ENUM(NSInteger, UIImageSymbolScale) {
    /// The system's usual size.
    UIImageSymbolScaleDefault API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = -1,
    /// Whatever the context suggests.
    UIImageSymbolScaleUnspecified API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = 0,
    UIImageSymbolScaleSmall API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = 1,
    UIImageSymbolScaleMedium API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolScaleLarge API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
} NS_SWIFT_NAME(UIImage.SymbolScale) API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// The stroke weight of a symbol, as font weights go.
typedef NS_ENUM(NSInteger, UIImageSymbolWeight) {
    UIImageSymbolWeightUnspecified API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = 0,
    UIImageSymbolWeightUltraLight API_AVAILABLE(ios(13.0), macCatalyst(13.1)) = 1,
    UIImageSymbolWeightThin API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightLight API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightRegular API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightMedium API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightSemibold API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightBold API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightHeavy API_AVAILABLE(ios(13.0), macCatalyst(13.1)),
    UIImageSymbolWeightBlack API_AVAILABLE(ios(13.0), macCatalyst(13.1))
} NS_SWIFT_NAME(UIImage.SymbolWeight) API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// How a symbol shows a variable value.
typedef NS_ENUM(NSInteger, UIImageSymbolVariableValueMode) {
    /// As the symbol prefers.
    UIImageSymbolVariableValueModeAutomatic = 0,
    /// By filling layers with color.
    UIImageSymbolVariableValueModeColor,
    /// By drawing part of a path.
    UIImageSymbolVariableValueModeDraw,
} NS_SWIFT_NAME(UIImage.SymbolVariableValueMode) API_AVAILABLE(ios(26.0), macCatalyst(26.0));

/// How colors fill a symbol.
typedef NS_ENUM(NSInteger, UIImageSymbolColorRenderingMode) {
    /// As the symbol prefers.
    UIImageSymbolColorRenderingModeAutomatic = 0,
    /// With flat colors.
    UIImageSymbolColorRenderingModeFlat,
    /// With gradients.
    UIImageSymbolColorRenderingModeGradient,
} NS_SWIFT_NAME(UIImage.SymbolColorRenderingMode) API_AVAILABLE(ios(26.0), macCatalyst(26.0));

/// How a symbol image is drawn: its size, weight, scale and colors. Values
/// not given are left to the context; laying one configuration over another
/// keeps what the upper one leaves out.
NS_SWIFT_NAME(UIImage.SymbolConfiguration)
API_AVAILABLE(ios(13.0), macCatalyst(13.1))
@interface UIImageSymbolConfiguration : UIImageConfiguration

/// A configuration that gives nothing.
@property (class, nonatomic, readonly) UIImageSymbolConfiguration *unspecifiedConfiguration API_AVAILABLE(ios(13.0), macCatalyst(13.1));

+ (instancetype)configurationWithScale:(UIImageSymbolScale)scale NS_SWIFT_NAME(configuration(scale:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (instancetype)configurationWithPointSize:(CGFloat)pointSize NS_SWIFT_NAME(configuration(pointSize:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (instancetype)configurationWithWeight:(UIImageSymbolWeight)weight NS_SWIFT_NAME(configuration(weight:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(UIImageSymbolWeight)weight NS_SWIFT_NAME(configuration(pointSize:weight:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
+ (instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(UIImageSymbolWeight)weight scale:(UIImageSymbolScale)scale NS_SWIFT_NAME(configuration(pointSize:weight:scale:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The size and weight of a text style's font, which grows with Dynamic Type.
+ (instancetype)configurationWithTextStyle:(UIFontTextStyle)textStyle NS_SWIFT_NAME(configuration(textStyle:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The same at a scale.
+ (instancetype)configurationWithTextStyle:(UIFontTextStyle)textStyle scale:(UIImageSymbolScale)scale NS_SWIFT_NAME(configuration(textStyle:scale:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The point size and weight of a font.
+ (instancetype)configurationWithFont:(UIFont *)font NS_SWIFT_NAME(configuration(font:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The same at a scale.
+ (instancetype)configurationWithFont:(UIFont *)font scale:(UIImageSymbolScale)scale NS_SWIFT_NAME(configuration(font:scale:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// Sets how a variable value shows; for the factory below.
- (void)_compatSetVariableValueMode:(NSInteger)mode;
/// Sets how colors fill the symbol; for the factory below.
- (void)_compatSetColorRenderingMode:(NSInteger)mode;
/// Layers tinted from one color.
+ (instancetype)configurationWithHierarchicalColor:(UIColor *)hierarchicalColor NS_SWIFT_NAME(configuration(hierarchicalColor:)) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// Layers in the colors given, in order.
+ (instancetype)configurationWithPaletteColors:(NSArray<UIColor *> *)paletteColors NS_SWIFT_NAME(configuration(paletteColors:)) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The symbol's own colors, where it has them.
+ (instancetype)configurationPreferringMulticolor API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// One color.
+ (instancetype)configurationPreferringMonochrome API_AVAILABLE(ios(16.0), macCatalyst(16.0));

/// This configuration less one of its values.
- (instancetype)configurationWithoutTextStyle API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (instancetype)configurationWithoutScale API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (instancetype)configurationWithoutWeight API_AVAILABLE(ios(13.0), macCatalyst(13.1));
- (instancetype)configurationWithoutPointSizeAndWeight API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// Whether the two give the same values.
- (BOOL)isEqualToConfiguration:(nullable UIImageSymbolConfiguration *)otherConfiguration API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

/// Factories that Swift sees as initializers.
@interface UIImageSymbolConfiguration (UIImageSymbolConfigurationModes)
/// A configuration of how a variable value shows.
+ (instancetype)configurationWithVariableValueMode:(UIImageSymbolVariableValueMode)variableValueMode NS_SWIFT_NAME(init(variableValueMode:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// A configuration of how colors fill the symbol.
+ (instancetype)configurationWithColorRenderingMode:(UIImageSymbolColorRenderingMode)mode NS_SWIFT_NAME(init(colorRenderingMode:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
@end

/// The font weight a symbol weight matches; regular for unspecified.
extern UIFontWeight UIFontWeightForImageSymbolWeight(UIImageSymbolWeight symbolWeight) NS_SWIFT_NAME(UIImage.SymbolWeight.fontWeight(self:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The symbol weight nearest a font weight.
extern UIImageSymbolWeight UIImageSymbolWeightForFontWeight(UIFontWeight fontWeight) NS_SWIFT_NAME(UIFont.Weight.symbolWeight(self:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));

NS_ASSUME_NONNULL_END

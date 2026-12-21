#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSImage.h>
#import <AppKit/NSFont.h>

NS_ASSUME_NONNULL_BEGIN

/// How a symbol image is drawn: its size, weight and scale, a text style to
/// size it by, and the rendering and colors it prefers. A configuration
/// leaves unset what it is not made with, so that laying one over another
/// keeps the other's settings there. Two configurations that set the same
/// things are equal.
API_UNAVAILABLE(macCatalyst) NS_SWIFT_NAME(NSImage.SymbolConfiguration)
@interface NSImageSymbolConfiguration : NSObject <NSCopying, NSSecureCoding>
/// A new configuration: this one with what the other sets laid over it.
- (instancetype)configurationByApplyingConfiguration:(NSImageSymbolConfiguration *)configuration;
@end

/// The ways to make a symbol configuration, declared apart because Swift sees them as initializers.
@interface NSImageSymbolConfiguration (NSImageSymbolConfigurationFactories)
/// A configuration of a point size, weight and scale.
+ (instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(NSFontWeight)weight scale:(NSImageSymbolScale)scale;
/// A configuration of a point size and weight.
+ (instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(NSFontWeight)weight;
/// A configuration sized by a text style, at a scale.
+ (instancetype)configurationWithTextStyle:(NSFontTextStyle)style scale:(NSImageSymbolScale)scale;
/// A configuration sized by a text style.
+ (instancetype)configurationWithTextStyle:(NSFontTextStyle)style;
/// A configuration of a scale alone.
+ (instancetype)configurationWithScale:(NSImageSymbolScale)scale;
/// A configuration preferring one color.
+ (instancetype)configurationPreferringMonochrome NS_SWIFT_NAME(preferringMonochrome());
/// A configuration preferring layers of one color.
+ (instancetype)configurationPreferringHierarchical NS_SWIFT_NAME(preferringHierarchical());
/// A configuration drawing layers of the color.
+ (instancetype)configurationWithHierarchicalColor:(NSColor *)hierarchicalColor;
/// A configuration drawing layers in the colors, in order.
+ (instancetype)configurationWithPaletteColors:(NSArray<NSColor *> *)paletteColors;
/// A configuration preferring the symbol's own colors.
+ (instancetype)configurationPreferringMulticolor NS_SWIFT_NAME(preferringMulticolor());
/// A configuration of how a variable value is shown.
+ (instancetype)configurationWithVariableValueMode:(NSImageSymbolVariableValueMode)variableValueMode;
/// A configuration of how colors are rendered.
+ (instancetype)configurationWithColorRenderingMode:(NSImageSymbolColorRenderingMode)mode;
@end

NS_ASSUME_NONNULL_END

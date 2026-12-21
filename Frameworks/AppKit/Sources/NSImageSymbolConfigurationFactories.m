#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift sees these factories as initializers, which an @implementation in
// Swift cannot provide, so they make a plain configuration and set it up
// through the Swift entries below.
@interface NSImageSymbolConfiguration (NSImageSymbolConfigurationEntries)
- (void)_appKitSetPointSize:(CGFloat)pointSize weight:(CGFloat)weight;
- (void)_appKitSetScale:(NSInteger)scale;
- (void)_appKitSetTextStyle:(NSString *)textStyle;
- (void)_appKitSetPreference:(NSInteger)preference;
- (void)_appKitSetHierarchicalColor:(NSColor *)color;
- (void)_appKitSetPaletteColors:(NSArray<NSColor *> *)colors;
- (void)_appKitSetVariableValueMode:(NSInteger)mode;
- (void)_appKitSetColorRenderingMode:(NSInteger)mode;
@end

@implementation NSImageSymbolConfiguration (NSImageSymbolConfigurationFactories)

+ (instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(NSFontWeight)weight scale:(NSImageSymbolScale)scale {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetPointSize:pointSize weight:weight];
    [made _appKitSetScale:scale];
    return made;
}

+ (instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(NSFontWeight)weight {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetPointSize:pointSize weight:weight];
    return made;
}

+ (instancetype)configurationWithTextStyle:(NSFontTextStyle)style scale:(NSImageSymbolScale)scale {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetTextStyle:style];
    [made _appKitSetScale:scale];
    return made;
}

+ (instancetype)configurationWithTextStyle:(NSFontTextStyle)style {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetTextStyle:style];
    return made;
}

+ (instancetype)configurationWithScale:(NSImageSymbolScale)scale {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetScale:scale];
    return made;
}

+ (instancetype)configurationPreferringMonochrome {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetPreference:1];
    return made;
}

+ (instancetype)configurationPreferringHierarchical {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetPreference:2];
    return made;
}

+ (instancetype)configurationPreferringMulticolor {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetPreference:3];
    return made;
}

+ (instancetype)configurationWithHierarchicalColor:(NSColor *)hierarchicalColor {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetHierarchicalColor:hierarchicalColor];
    return made;
}

+ (instancetype)configurationWithPaletteColors:(NSArray<NSColor *> *)paletteColors {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetPaletteColors:paletteColors];
    return made;
}

+ (instancetype)configurationWithVariableValueMode:(NSImageSymbolVariableValueMode)variableValueMode {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetVariableValueMode:variableValueMode];
    return made;
}

+ (instancetype)configurationWithColorRenderingMode:(NSImageSymbolColorRenderingMode)mode {
    NSImageSymbolConfiguration *made = [[self alloc] init];
    [made _appKitSetColorRenderingMode:mode];
    return made;
}

@end
#endif

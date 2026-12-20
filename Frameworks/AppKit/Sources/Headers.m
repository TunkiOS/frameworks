#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NSColorSpaceName NSCalibratedRGBColorSpace = @"NSCalibratedRGBColorSpace";
NSColorSpaceName NSDeviceRGBColorSpace = @"NSDeviceRGBColorSpace";
NSColorSpaceName NSCalibratedWhiteColorSpace = @"NSCalibratedWhiteColorSpace";
NSColorSpaceName NSDeviceWhiteColorSpace = @"NSDeviceWhiteColorSpace";
NSColorSpaceName NSDeviceCMYKColorSpace = @"NSDeviceCMYKColorSpace";
NSColorSpaceName NSNamedColorSpace = @"NSNamedColorSpace";
NSColorSpaceName NSPatternColorSpace = @"NSPatternColorSpace";
NSColorSpaceName NSCustomColorSpace = @"NSCustomColorSpace";
NSColorSpaceName NSCalibratedBlackColorSpace = @"NSCalibratedBlackColorSpace";
NSColorSpaceName NSDeviceBlackColorSpace = @"NSDeviceBlackColorSpace";
NSNotificationName NSSystemColorsDidChangeNotification = @"NSSystemColorsDidChangeNotification";

NSAppearanceName const NSAppearanceNameAqua = @"NSAppearanceNameAqua";
NSAppearanceName const NSAppearanceNameDarkAqua = @"NSAppearanceNameDarkAqua";
NSAppearanceName const NSAppearanceNameLightContent = @"NSAppearanceNameLightContent";
NSAppearanceName const NSAppearanceNameVibrantDark = @"NSAppearanceNameVibrantDark";
NSAppearanceName const NSAppearanceNameVibrantLight = @"NSAppearanceNameVibrantLight";
NSAppearanceName const NSAppearanceNameAccessibilityHighContrastAqua = @"NSAppearanceNameAccessibilityAqua";
NSAppearanceName const NSAppearanceNameAccessibilityHighContrastDarkAqua = @"NSAppearanceNameAccessibilityDarkAqua";
NSAppearanceName const NSAppearanceNameAccessibilityHighContrastVibrantLight = @"NSAppearanceNameAccessibilityVibrantLight";
NSAppearanceName const NSAppearanceNameAccessibilityHighContrastVibrantDark = @"NSAppearanceNameAccessibilityVibrantDark";

@interface NSAppearance (SwiftAppearanceBoundary)
+ (nullable NSAppearance *)_appearanceNamed:(NSAppearanceName)name;
@end

@implementation NSAppearance (AppearanceFactories)
+ (nullable NSAppearance *)appearanceNamed:(NSAppearanceName)name {
    return [self _appearanceNamed:name];
}
@end

@interface NSWindow (SwiftAppearanceSourceBoundary)
- (id)_appearanceSourceObject;
- (void)_setAppearanceSourceObject:(nullable id)source;
@end

@implementation NSWindow (WindowAppearanceSource)
- (NSObject<NSAppearanceCustomization> *)appearanceSource {
    return [self _appearanceSourceObject];
}
- (void)setAppearanceSource:(NSObject<NSAppearanceCustomization> *)source {
    [self _setAppearanceSourceObject:source];
}
@end
#endif

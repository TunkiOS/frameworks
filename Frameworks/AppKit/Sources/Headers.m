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
const NSPasteboardType NSPasteboardTypeHTML = @"public.html";
const NSPasteboardType NSPasteboardTypePDF = @"com.adobe.pdf";
const NSPasteboardType NSPasteboardTypePNG = @"public.png";
const NSPasteboardType NSPasteboardTypeRTF = @"public.rtf";
const NSPasteboardType NSPasteboardTypeRTFD = @"com.apple.flat-rtfd";
const NSPasteboardType NSPasteboardTypeTIFF = @"public.tiff";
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

// Attribute keys and font weights, which are exported data.
NSAttributedStringKey const NSFontAttributeName = @"NSFont";
NSAttributedStringKey const NSParagraphStyleAttributeName = @"NSParagraphStyle";
NSAttributedStringKey const NSForegroundColorAttributeName = @"NSColor";
NSAttributedStringKey const NSBackgroundColorAttributeName = @"NSBackgroundColor";
NSAttributedStringKey const NSUnderlineStyleAttributeName = @"NSUnderline";
NSAttributedStringKey const NSStrikethroughStyleAttributeName = @"NSStrikethrough";
NSAttributedStringKey const NSUnderlineColorAttributeName = @"NSUnderlineColor";
NSAttributedStringKey const NSStrikethroughColorAttributeName = @"NSStrikethroughColor";
NSAttributedStringKey const NSKernAttributeName = @"NSKern";
NSAttributedStringKey const NSBaselineOffsetAttributeName = @"NSBaselineOffset";
NSAttributedStringKey const NSAttachmentAttributeName = @"NSAttachment";
const NSFontWeight NSFontWeightUltraLight = -0.8;
const NSFontWeight NSFontWeightThin = -0.6;
const NSFontWeight NSFontWeightLight = -0.4;
const NSFontWeight NSFontWeightRegular = 0.0;
const NSFontWeight NSFontWeightMedium = 0.23;
const NSFontWeight NSFontWeightSemibold = 0.3;
const NSFontWeight NSFontWeightBold = 0.4;
const NSFontWeight NSFontWeightHeavy = 0.56;
const NSFontWeight NSFontWeightBlack = 0.62;
const NSPrintJobDispositionValue NSPrintSpoolJob = @"NSPrintSpoolJob";
const NSPrintJobDispositionValue NSPrintPreviewJob = @"NSPrintPreviewJob";
const NSPrintJobDispositionValue NSPrintSaveJob = @"NSPrintSaveJob";
const NSPrintJobDispositionValue NSPrintCancelJob = @"NSPrintCancelJob";
const NSToolbarUserInfoKey NSToolbarItemKey = @"item";
const NSToolbarUserInfoKey NSToolbarNewIndexKey = @"newIndex";
NSNotificationName NSToolbarWillAddItemNotification = @"NSToolbarWillAddItemNotification";
NSNotificationName NSToolbarDidRemoveItemNotification = @"NSToolbarDidRemoveItemNotification";
NSToolbarItemIdentifier NSToolbarSpaceItemIdentifier = @"NSToolbarSpaceItem";
NSToolbarItemIdentifier NSToolbarFlexibleSpaceItemIdentifier = @"NSToolbarFlexibleSpaceItem";
NSToolbarItemIdentifier NSToolbarShowColorsItemIdentifier = @"NSToolbarShowColorsItem";
NSToolbarItemIdentifier NSToolbarShowFontsItemIdentifier = @"NSToolbarShowFontsItem";
NSToolbarItemIdentifier NSToolbarPrintItemIdentifier = @"NSToolbarPrintItem";
NSToolbarItemIdentifier NSToolbarToggleSidebarItemIdentifier = @"NSToolbarToggleSidebarItem";
NSToolbarItemIdentifier NSToolbarToggleInspectorItemIdentifier = @"NSToolbarToggleInspectorItem";
NSToolbarItemIdentifier NSToolbarCloudSharingItemIdentifier = @"NSToolbarCloudSharingItem";
NSToolbarItemIdentifier NSToolbarWritingToolsItemIdentifier = @"NSToolbarWritingToolsItem";
NSToolbarItemIdentifier NSToolbarSidebarTrackingSeparatorItemIdentifier = @"NSToolbarSidebarTrackingSeparatorItemIdentifier";
NSToolbarItemIdentifier NSToolbarInspectorTrackingSeparatorItemIdentifier = @"NSToolbarInspectorTrackingSeparatorItemIdentifier";
NSToolbarItemIdentifier NSToolbarSeparatorItemIdentifier = @"NSToolbarSeparatorItem";
NSToolbarItemIdentifier NSToolbarCustomizeToolbarItemIdentifier = @"NSToolbarCustomizeToolbarItem";
NSTouchBarItemIdentifier const NSTouchBarItemIdentifierFixedSpaceSmall = @"NSTouchBarItemIdentifierFixedSpaceSmall";
NSTouchBarItemIdentifier const NSTouchBarItemIdentifierFixedSpaceLarge = @"NSTouchBarItemIdentifierFixedSpaceLarge";
NSTouchBarItemIdentifier const NSTouchBarItemIdentifierFlexibleSpace = @"NSTouchBarItemIdentifierFlexibleSpace";
NSTouchBarItemIdentifier const NSTouchBarItemIdentifierOtherItemsProxy = @"NSTouchBarItemIdentifierOtherItemsProxy";
#endif

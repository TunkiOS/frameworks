// Placeholder bodies for AppKitPlaceholders.h. Written by Scripts/appkit-placeholders.py.
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <AppKit/AppKitPlaceholders.h>

__attribute__((noreturn)) static void AppKitPlaceholder(const char *name) {
    fprintf(stderr, "AppKit: %s is not implemented\n", name);
    abort();
}

NSWindowDepth NSBestDepth( NSColorSpaceName _Nonnull colorSpace, NSInteger bps, NSInteger bpp, BOOL planar, BOOL * _Nullable exactMatch) { AppKitPlaceholder(__func__); }
BOOL NSPlanarFromDepth( NSWindowDepth depth) { AppKitPlaceholder(__func__); }
NSColorSpaceName _Nullable NSColorSpaceFromDepth( NSWindowDepth depth) { AppKitPlaceholder(__func__); }
NSInteger NSBitsPerSampleFromDepth( NSWindowDepth depth) { AppKitPlaceholder(__func__); }
NSInteger NSBitsPerPixelFromDepth( NSWindowDepth depth) { AppKitPlaceholder(__func__); }
NSInteger NSNumberOfColorComponents( NSColorSpaceName _Nonnull colorSpaceName) { AppKitPlaceholder(__func__); }
const NSWindowDepth * _Nonnull NSAvailableWindowDepths(void) { AppKitPlaceholder(__func__); }
NSRect NSDrawTiledRects( NSRect boundsRect, NSRect clipRect, const NSRectEdge * _Nonnull sides, const CGFloat * _Nonnull grays, NSInteger count) { AppKitPlaceholder(__func__); }
void NSDrawGrayBezel( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDrawGroove( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDrawWhiteBezel( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDrawButton( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
NSColor * _Nullable NSReadPixel( NSPoint passedPoint) { AppKitPlaceholder(__func__); }
void NSDrawBitmap( NSRect rect, NSInteger width, NSInteger height, NSInteger bps, NSInteger spp, NSInteger bpp, NSInteger bpr, BOOL isPlanar, BOOL hasAlpha, NSColorSpaceName _Nonnull colorSpaceName, const unsigned char *const _Nullable data[5]) { AppKitPlaceholder(__func__); }
void NSHighlightRect( NSRect rect) { AppKitPlaceholder(__func__); }
void NSBeep(void) { AppKitPlaceholder(__func__); }
NSInteger NSGetWindowServerMemory( NSInteger context, NSInteger * _Nonnull virtualMemory, NSInteger * _Nonnull windowBackingMemory, NSString * _Nonnull __autoreleasing * _Nonnull windowDumpString) { AppKitPlaceholder(__func__); }
NSRect NSDrawColorTiledRects( NSRect boundsRect, NSRect clipRect, const NSRectEdge * _Nonnull sides, NSColor * _Nonnull __autoreleasing * _Nonnull colors, NSInteger count) { AppKitPlaceholder(__func__); }
void NSDrawDarkBezel( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDrawLightBezel( NSRect rect, NSRect clipRect) { AppKitPlaceholder(__func__); }
void NSDottedFrameRect( NSRect rect) { AppKitPlaceholder(__func__); }
void NSSetFocusRingStyle( NSFocusRingPlacement placement) { AppKitPlaceholder(__func__); }
void NSDisableScreenUpdates(void) { AppKitPlaceholder(__func__); }
void NSEnableScreenUpdates(void) { AppKitPlaceholder(__func__); }
void NSShowAnimationEffect( NSAnimationEffect animationEffect, NSPoint centerLocation, NSSize size, id _Nullable animationDelegate, SEL _Nullable didEndSelector, void * _Nullable contextInfo) { AppKitPlaceholder(__func__); }
void NSCountWindows( NSInteger * _Nonnull count) { AppKitPlaceholder(__func__); }
void NSWindowList( NSInteger size, NSInteger list[]) { AppKitPlaceholder(__func__); }
void NSCountWindowsForContext( NSInteger context, NSInteger * _Nonnull count) { AppKitPlaceholder(__func__); }
void NSWindowListForContext( NSInteger context, NSInteger size, NSInteger list[]) { AppKitPlaceholder(__func__); }
void NSCopyBits( NSInteger srcGState, NSRect srcRect, NSPoint destPoint) { AppKitPlaceholder(__func__); }
void NSAccessibilityPostNotificationWithUserInfo( id _Nonnull element, NSAccessibilityNotificationName _Nonnull notification, NSDictionary<NSAccessibilityNotificationUserInfoKey,id> * _Nullable userInfo) { AppKitPlaceholder(__func__); }
NSRect NSAccessibilityFrameInView( NSView * _Nonnull parentView, NSRect frame) { AppKitPlaceholder(__func__); }
NSPoint NSAccessibilityPointInView( NSView * _Nonnull parentView, NSPoint point) { AppKitPlaceholder(__func__); }
BOOL NSAccessibilitySetMayContainProtectedContent( BOOL flag) { AppKitPlaceholder(__func__); }
NSString * _Nullable NSAccessibilityRoleDescription( NSAccessibilityRole _Nonnull role, NSAccessibilitySubrole _Nullable subrole) { AppKitPlaceholder(__func__); }
NSString * _Nullable NSAccessibilityRoleDescriptionForUIElement( id _Nonnull element) { AppKitPlaceholder(__func__); }
NSString * _Nullable NSAccessibilityActionDescription( NSAccessibilityActionName _Nonnull action) { AppKitPlaceholder(__func__); }
void NSAccessibilityRaiseBadArgumentException( id _Null_unspecified element, NSAccessibilityAttributeName _Null_unspecified attribute, id _Null_unspecified value) { AppKitPlaceholder(__func__); }
id _Nullable NSAccessibilityUnignoredAncestor( id _Nonnull element) { AppKitPlaceholder(__func__); }
id _Nullable NSAccessibilityUnignoredDescendant( id _Nonnull element) { AppKitPlaceholder(__func__); }
NSArray * _Nonnull NSAccessibilityUnignoredChildren( NSArray * _Nonnull originalChildren) { AppKitPlaceholder(__func__); }
NSArray * _Nonnull NSAccessibilityUnignoredChildrenForOnlyChild( id _Nonnull originalChild) { AppKitPlaceholder(__func__); }
void NSAccessibilityPostNotification( id _Nonnull element, NSAccessibilityNotificationName _Nonnull notification) { AppKitPlaceholder(__func__); }
NSPasteboardType _Nullable NSCreateFilenamePboardType( NSString * _Nonnull fileType) { AppKitPlaceholder(__func__); }
NSPasteboardType _Nullable NSCreateFileContentsPboardType( NSString * _Nonnull fileType) { AppKitPlaceholder(__func__); }
NSString * _Nullable NSGetFileType( NSPasteboardType _Nonnull pboardType) { AppKitPlaceholder(__func__); }
NSArray<NSString *> * _Nullable NSGetFileTypes( NSArray<NSPasteboardType> * _Nonnull pboardTypes) { AppKitPlaceholder(__func__); }
void NSDrawThreePartImage( NSRect frame, NSImage * _Nullable startCap, NSImage * _Nullable centerFill, NSImage * _Nullable endCap, BOOL vertical, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) { AppKitPlaceholder(__func__); }
void NSDrawNinePartImage( NSRect frame, NSImage * _Nullable topLeftCorner, NSImage * _Nullable topEdgeFill, NSImage * _Nullable topRightCorner, NSImage * _Nullable leftEdgeFill, NSImage * _Nullable centerFill, NSImage * _Nullable rightEdgeFill, NSImage * _Nullable bottomLeftCorner, NSImage * _Nullable bottomEdgeFill, NSImage * _Nullable bottomRightCorner, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) { AppKitPlaceholder(__func__); }
BOOL NSIsControllerMarker( id _Nullable object) { AppKitPlaceholder(__func__); }
int NSApplicationMain( int argc, const char * _Nonnull argv[]) { AppKitPlaceholder(__func__); }
BOOL NSApplicationLoad(void) { AppKitPlaceholder(__func__); }
BOOL NSShowsServicesMenuItem( NSString * _Nonnull itemName) { AppKitPlaceholder(__func__); }
NSInteger NSSetShowsServicesMenuItem( NSString * _Nonnull itemName, BOOL enabled) { AppKitPlaceholder(__func__); }
void NSUpdateDynamicServices(void) { AppKitPlaceholder(__func__); }
BOOL NSPerformService( NSString * _Nonnull itemName, NSPasteboard * _Nullable pboard) { AppKitPlaceholder(__func__); }
void NSRegisterServicesProvider( id _Nullable provider, NSServiceProviderName _Nonnull name) { AppKitPlaceholder(__func__); }
void NSUnregisterServicesProvider( NSServiceProviderName _Nonnull name) { AppKitPlaceholder(__func__); }
NSInteger NSConvertGlyphsToPackedGlyphs( NSGlyph * _Nonnull glBuf, NSInteger count, NSMultibyteGlyphPacking packing, char * _Nonnull packedGlyphs) { AppKitPlaceholder(__func__); }
NSInteger NSRunAlertPanelRelativeToWindow( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...) { AppKitPlaceholder(__func__); }
NSInteger NSRunInformationalAlertPanelRelativeToWindow( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...) { AppKitPlaceholder(__func__); }
NSInteger NSRunCriticalAlertPanelRelativeToWindow( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...) { AppKitPlaceholder(__func__); }
NSInteger NSRunAlertPanel( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) { AppKitPlaceholder(__func__); }
NSInteger NSRunInformationalAlertPanel( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) { AppKitPlaceholder(__func__); }
NSInteger NSRunCriticalAlertPanel( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) { AppKitPlaceholder(__func__); }
void NSBeginAlertSheet( NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) { AppKitPlaceholder(__func__); }
void NSBeginInformationalAlertSheet( NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) { AppKitPlaceholder(__func__); }
void NSBeginCriticalAlertSheet( NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) { AppKitPlaceholder(__func__); }
id NSGetAlertPanel( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) { AppKitPlaceholder(__func__); }
id NSGetInformationalAlertPanel( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) { AppKitPlaceholder(__func__); }
id NSGetCriticalAlertPanel( NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) { AppKitPlaceholder(__func__); }
void NSReleaseAlertPanel( id panel) { AppKitPlaceholder(__func__); }
NSDictionary<NSString *,id> * _Nonnull _NSDictionaryOfVariableBindings( NSString * _Nonnull commaSeparatedKeysString, id _Nullable firstValue, ...) { AppKitPlaceholder(__func__); }
NSInterfaceStyle NSInterfaceStyleForKey( NSString *key, NSResponder *responder) { AppKitPlaceholder(__func__); }
void NSOpenGLSetOption( NSOpenGLGlobalOption pname, GLint param) { AppKitPlaceholder(__func__); }
void NSOpenGLGetOption( NSOpenGLGlobalOption pname, GLint * _Nonnull param) { AppKitPlaceholder(__func__); }
void NSOpenGLGetVersion( GLint * _Nullable major, GLint * _Nullable minor) { AppKitPlaceholder(__func__); }

@implementation NSAccessibilityCustomAction
- (nonnull instancetype)initWithName:(nonnull NSString *)name handler:(BOOL (^ _Nullable __strong)(void))handler { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name target:(nonnull id<NSObject>)target selector:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
@end

@implementation NSAccessibilityElement
+ (nonnull id)accessibilityElementWithRole:(nonnull NSAccessibilityRole)role frame:(NSRect)frame label:(nullable NSString *)label parent:(nullable id)parent { AppKitPlaceholder(__func__); }
- (void)accessibilityAddChildElement:(nonnull NSAccessibilityElement *)childElement { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
@end

@implementation NSAccessibilityCustomRotor
- (nonnull instancetype)initWithLabel:(nonnull NSString *)label itemSearchDelegate:(nonnull id<NSAccessibilityCustomRotorItemSearchDelegate>)itemSearchDelegate { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithRotorType:(NSAccessibilityCustomRotorType)rotorType itemSearchDelegate:(nonnull id<NSAccessibilityCustomRotorItemSearchDelegate>)itemSearchDelegate { AppKitPlaceholder(__func__); }
@end

@implementation NSAccessibilityCustomRotorSearchParameters
@end

@implementation NSAccessibilityCustomRotorItemResult
- (nonnull instancetype)initWithTargetElement:(nonnull id<NSAccessibilityElement>)targetElement { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithItemLoadingToken:(nonnull NSAccessibilityLoadingToken)itemLoadingToken customLabel:(nonnull NSString *)customLabel { AppKitPlaceholder(__func__); }
@end

@implementation NSWorkspace
+ (NSWorkspace *)sharedWorkspace { AppKitPlaceholder(__func__); }
- (BOOL)openURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (void)openURL:(nonnull NSURL *)url configuration:(nonnull NSWorkspaceOpenConfiguration *)configuration completionHandler:(void (^ _Nullable __strong)(NSRunningApplication * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)openURLs:(nonnull NSArray<NSURL *> *)urls withApplicationAtURL:(nonnull NSURL *)applicationURL configuration:(nonnull NSWorkspaceOpenConfiguration *)configuration completionHandler:(void (^ _Nullable __strong)(NSRunningApplication * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)openApplicationAtURL:(nonnull NSURL *)applicationURL configuration:(nonnull NSWorkspaceOpenConfiguration *)configuration completionHandler:(void (^ _Nullable __strong)(NSRunningApplication * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (BOOL)selectFile:(nullable NSString *)fullPath inFileViewerRootedAtPath:(nonnull NSString *)rootFullPath { AppKitPlaceholder(__func__); }
- (void)activateFileViewerSelectingURLs:(nonnull NSArray<NSURL *> *)fileURLs { AppKitPlaceholder(__func__); }
- (BOOL)showSearchResultsForQueryString:(nonnull NSString *)queryString { AppKitPlaceholder(__func__); }
- (void)noteFileSystemChanged:(nonnull NSString *)path { AppKitPlaceholder(__func__); }
- (BOOL)isFilePackageAtPath:(nonnull NSString *)fullPath { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)iconForFile:(nonnull NSString *)fullPath { AppKitPlaceholder(__func__); }
- (nullable NSImage *)iconForFiles:(nonnull NSArray<NSString *> *)fullPaths { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)iconForContentType:(nonnull UTType *)contentType { AppKitPlaceholder(__func__); }
- (BOOL)setIcon:(nullable NSImage *)image forFile:(nonnull NSString *)fullPath options:(NSWorkspaceIconCreationOptions)options { AppKitPlaceholder(__func__); }
- (void)recycleURLs:(nonnull NSArray<NSURL *> *)URLs completionHandler:(void (^ _Nullable __strong)(NSDictionary<NSURL *,NSURL *> * _Nonnull __strong, NSError * _Nullable __strong))handler { AppKitPlaceholder(__func__); }
- (void)duplicateURLs:(nonnull NSArray<NSURL *> *)URLs completionHandler:(void (^ _Nullable __strong)(NSDictionary<NSURL *,NSURL *> * _Nonnull __strong, NSError * _Nullable __strong))handler { AppKitPlaceholder(__func__); }
- (BOOL)getFileSystemInfoForPath:(nonnull NSString *)fullPath isRemovable:(nullable BOOL *)removableFlag isWritable:(nullable BOOL *)writableFlag isUnmountable:(nullable BOOL *)unmountableFlag description:(NSString * _Nullable __autoreleasing * _Nullable)description type:(NSString * _Nullable __autoreleasing * _Nullable)fileSystemType { AppKitPlaceholder(__func__); }
- (BOOL)unmountAndEjectDeviceAtPath:(nonnull NSString *)path { AppKitPlaceholder(__func__); }
- (BOOL)unmountAndEjectDeviceAtURL:(nonnull NSURL *)url error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (NSInteger)extendPowerOffBy:(NSInteger)requested { AppKitPlaceholder(__func__); }
- (void)hideOtherApplications { AppKitPlaceholder(__func__); }
- (nullable NSURL *)URLForApplicationWithBundleIdentifier:(nonnull NSString *)bundleIdentifier { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSURL *> *)URLsForApplicationsWithBundleIdentifier:(nonnull NSString *)bundleIdentifier { AppKitPlaceholder(__func__); }
- (nullable NSURL *)URLForApplicationToOpenURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSURL *> *)URLsForApplicationsToOpenURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (void)setDefaultApplicationAtURL:(nonnull NSURL *)applicationURL toOpenContentTypeOfFileAtURL:(nonnull NSURL *)url completionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)setDefaultApplicationAtURL:(nonnull NSURL *)applicationURL toOpenURLsWithScheme:(nonnull NSString *)urlScheme completionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)setDefaultApplicationAtURL:(nonnull NSURL *)applicationURL toOpenFileAtURL:(nonnull NSURL *)url completionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (nullable NSURL *)URLForApplicationToOpenContentType:(nonnull UTType *)contentType { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSURL *> *)URLsForApplicationsToOpenContentType:(nonnull UTType *)contentType { AppKitPlaceholder(__func__); }
- (void)setDefaultApplicationAtURL:(nonnull NSURL *)applicationURL toOpenContentType:(nonnull UTType *)contentType completionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSWorkspaceOpenConfiguration
+ (nonnull instancetype)configuration { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSWorkspaceAuthorization
@end

@implementation NSTouch
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPasteboard
+ (NSPasteboard *)generalPasteboard { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardWithName:(nonnull NSPasteboardName)name { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardWithUniqueName { AppKitPlaceholder(__func__); }
- (oneway void)releaseGlobally { AppKitPlaceholder(__func__); }
- (NSInteger)prepareForNewContentsWithOptions:(NSPasteboardContentsOptions)options { AppKitPlaceholder(__func__); }
- (NSInteger)clearContents { AppKitPlaceholder(__func__); }
- (BOOL)writeObjects:(nonnull NSArray<id<NSPasteboardWriting>> *)objects { AppKitPlaceholder(__func__); }
- (nullable NSArray *)readObjectsForClasses:(nonnull NSArray<Class> *)classArray options:(nullable NSDictionary<NSPasteboardReadingOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (NSUInteger)indexOfPasteboardItem:(nonnull NSPasteboardItem *)pasteboardItem { AppKitPlaceholder(__func__); }
- (BOOL)canReadItemWithDataConformingToTypes:(nonnull NSArray<NSString *> *)types { AppKitPlaceholder(__func__); }
- (BOOL)canReadObjectForClasses:(nonnull NSArray<Class> *)classArray options:(nullable NSDictionary<NSPasteboardReadingOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (NSInteger)declareTypes:(nonnull NSArray<NSPasteboardType> *)newTypes owner:(nullable id)newOwner { AppKitPlaceholder(__func__); }
- (NSInteger)addTypes:(nonnull NSArray<NSPasteboardType> *)newTypes owner:(nullable id)newOwner { AppKitPlaceholder(__func__); }
- (nullable NSPasteboardType)availableTypeFromArray:(nonnull NSArray<NSPasteboardType> *)types { AppKitPlaceholder(__func__); }
- (BOOL)setData:(nullable NSData *)data forType:(nonnull NSPasteboardType)dataType { AppKitPlaceholder(__func__); }
- (BOOL)setPropertyList:(nonnull id)plist forType:(nonnull NSPasteboardType)dataType { AppKitPlaceholder(__func__); }
- (BOOL)setString:(nonnull NSString *)string forType:(nonnull NSPasteboardType)dataType { AppKitPlaceholder(__func__); }
- (nullable NSData *)dataForType:(nonnull NSPasteboardType)dataType { AppKitPlaceholder(__func__); }
- (nullable id)propertyListForType:(nonnull NSPasteboardType)dataType { AppKitPlaceholder(__func__); }
- (nullable NSString *)stringForType:(nonnull NSPasteboardType)dataType { AppKitPlaceholder(__func__); }
- (void)detectPatternsForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSSet<NSPasteboardDetectionPattern> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectValuesForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardDetectionPattern,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectMetadataForTypes:(nonnull NSSet<NSPasteboardMetadataType> *)types completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardMetadataType,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSRunningApplication
- (BOOL)hide { AppKitPlaceholder(__func__); }
- (BOOL)unhide { AppKitPlaceholder(__func__); }
- (BOOL)activateFromApplication:(nonnull NSRunningApplication *)application options:(NSApplicationActivationOptions)options __attribute__((swift_name("activate(from:options:)"))) { AppKitPlaceholder(__func__); }
- (BOOL)activateWithOptions:(NSApplicationActivationOptions)options { AppKitPlaceholder(__func__); }
- (BOOL)terminate { AppKitPlaceholder(__func__); }
- (BOOL)forceTerminate { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSRunningApplication *> *)runningApplicationsWithBundleIdentifier:(nonnull NSString *)bundleIdentifier { AppKitPlaceholder(__func__); }
+ (nullable instancetype)runningApplicationWithProcessIdentifier:(pid_t)pid { AppKitPlaceholder(__func__); }
+ (__kindof NSRunningApplication *)currentApplication { AppKitPlaceholder(__func__); }
+ (void)terminateAutomaticallyTerminableApplications { AppKitPlaceholder(__func__); }
@end

@implementation NSNib
- (nullable instancetype)initWithNibNamed:(nonnull NSNibName)nibName bundle:(nullable NSBundle *)bundle { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithNibData:(nonnull NSData *)nibData bundle:(nullable NSBundle *)bundle { AppKitPlaceholder(__func__); }
- (BOOL)instantiateWithOwner:(nullable id)owner topLevelObjects:(NSArray * _Nullable __autoreleasing * _Nullable)topLevelObjects { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSAnimation
- (nonnull instancetype)initWithDuration:(NSTimeInterval)duration animationCurve:(NSAnimationCurve)animationCurve { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)startAnimation { AppKitPlaceholder(__func__); }
- (void)stopAnimation { AppKitPlaceholder(__func__); }
- (void)addProgressMark:(NSAnimationProgress)progressMark { AppKitPlaceholder(__func__); }
- (void)removeProgressMark:(NSAnimationProgress)progressMark { AppKitPlaceholder(__func__); }
- (void)startWhenAnimation:(nonnull NSAnimation *)animation reachesProgress:(NSAnimationProgress)startProgress { AppKitPlaceholder(__func__); }
- (void)stopWhenAnimation:(nonnull NSAnimation *)animation reachesProgress:(NSAnimationProgress)stopProgress { AppKitPlaceholder(__func__); }
- (void)clearStartAnimation { AppKitPlaceholder(__func__); }
- (void)clearStopAnimation { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSViewAnimation
- (nonnull instancetype)initWithViewAnimations:(nonnull NSArray<NSDictionary<NSViewAnimationKey,id> *> *)viewAnimations { AppKitPlaceholder(__func__); }
@end

@implementation NSText
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)replaceCharactersInRange:(NSRange)range withString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (void)replaceCharactersInRange:(NSRange)range withRTF:(nonnull NSData *)rtfData { AppKitPlaceholder(__func__); }
- (void)replaceCharactersInRange:(NSRange)range withRTFD:(nonnull NSData *)rtfdData { AppKitPlaceholder(__func__); }
- (nullable NSData *)RTFFromRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)RTFDFromRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (BOOL)writeRTFDToFile:(nonnull NSString *)path atomically:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)readRTFDFromFile:(nonnull NSString *)path { AppKitPlaceholder(__func__); }
- (void)scrollRangeToVisible:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)setTextColor:(nullable NSColor *)color range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)setFont:(nonnull NSFont *)font range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)sizeToFit { AppKitPlaceholder(__func__); }
- (void)copy:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)copyFont:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)copyRuler:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)cut:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)delete:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)paste:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)pasteFont:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)pasteRuler:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)changeFont:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)alignLeft:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)alignRight:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)alignCenter:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)subscript:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)superscript:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)underline:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)unscript:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)showGuessPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)checkSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggleRuler:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)changeSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)ignoreSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSTextTab
+ (nonnull NSCharacterSet *)columnTerminatorsForLocale:(nullable NSLocale *)aLocale { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithTextAlignment:(NSTextAlignment)alignment location:(CGFloat)loc options:(nonnull NSDictionary<NSTextTabOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSPrinter
+ (NSArray<NSString *> *)printerNames { AppKitPlaceholder(__func__); }
+ (NSArray<NSPrinterTypeName> *)printerTypes { AppKitPlaceholder(__func__); }
+ (nullable NSPrinter *)printerWithName:(nonnull NSString *)name { AppKitPlaceholder(__func__); }
+ (nullable NSPrinter *)printerWithType:(nonnull NSPrinterTypeName)type { AppKitPlaceholder(__func__); }
- (NSSize)pageSizeForPaper:(nonnull NSPrinterPaperName)paperName { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintInfo
+ (NSPrintInfo *)sharedPrintInfo { AppKitPlaceholder(__func__); }
+ (void)setSharedPrintInfo:(NSPrintInfo *)value { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDictionary:(nonnull NSDictionary<NSPrintInfoAttributeKey,id> *)attributes { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull NSMutableDictionary<NSPrintInfoAttributeKey,id> *)dictionary { AppKitPlaceholder(__func__); }
- (void)setUpPrintOperationDefaultValues { AppKitPlaceholder(__func__); }
+ (NSPrinter *)defaultPrinter { AppKitPlaceholder(__func__); }
- (nonnull void *)PMPrintSession { AppKitPlaceholder(__func__); }
- (nonnull void *)PMPageFormat { AppKitPlaceholder(__func__); }
- (nonnull void *)PMPrintSettings { AppKitPlaceholder(__func__); }
- (void)updateFromPMPageFormat { AppKitPlaceholder(__func__); }
- (void)updateFromPMPrintSettings { AppKitPlaceholder(__func__); }
- (void)takeSettingsFromPDFInfo:(nonnull NSPDFInfo *)inPDFInfo { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSBindingSelectionMarker
+ (NSBindingSelectionMarker *)multipleValuesSelectionMarker { AppKitPlaceholder(__func__); }
+ (NSBindingSelectionMarker *)noSelectionMarker { AppKitPlaceholder(__func__); }
+ (NSBindingSelectionMarker *)notApplicableSelectionMarker { AppKitPlaceholder(__func__); }
+ (void)setDefaultPlaceholder:(nullable id)placeholder forMarker:(nullable NSBindingSelectionMarker *)marker onClass:(nonnull Class)objectClass withBinding:(nonnull NSBindingName)binding { AppKitPlaceholder(__func__); }
+ (nullable id)defaultPlaceholderForMarker:(nullable NSBindingSelectionMarker *)marker onClass:(nonnull Class)objectClass withBinding:(nonnull NSBindingName)binding { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPreviewRepresentingActivityItem
- (nonnull instancetype)initWithItem:(nonnull id)item title:(nullable NSString *)title image:(nullable NSImage *)image icon:(nullable NSImage *)icon { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithItem:(nonnull id)item title:(nullable NSString *)title imageProvider:(nullable NSItemProvider *)imageProvider iconProvider:(nullable NSItemProvider *)iconProvider { AppKitPlaceholder(__func__); }
- (id)item { AppKitPlaceholder(__func__); }
@end

@implementation NSDocument
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
+ (BOOL)canConcurrentlyReadDocumentsOfType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable instancetype)initForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(nonnull NSURL *)contentsURL ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)performActivityWithSynchronousWaiting:(BOOL)waitSynchronously usingBlock:(nonnull void (^)(void (^ _Nonnull __strong)(void)))block { AppKitPlaceholder(__func__); }
- (void)continueActivityUsingBlock:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (void)continueAsynchronousWorkOnMainThreadUsingBlock:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (void)performSynchronousFileAccessUsingBlock:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (void)performAsynchronousFileAccessUsingBlock:(nonnull void (^)(void (^ _Nonnull __strong)(void)))block { AppKitPlaceholder(__func__); }
- (void)revertDocumentToSaved:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)revertToContentsOfURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)readFromURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)readFromFileWrapper:(nonnull NSFileWrapper *)fileWrapper ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)readFromData:(nonnull NSData *)data ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable NSFileWrapper *)fileWrapperOfType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable NSData *)dataOfType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)unblockUserInteraction { AppKitPlaceholder(__func__); }
- (BOOL)writeSafelyToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable NSDictionary<NSString *,id> *)fileAttributesToWriteToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)saveDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)saveDocumentAs:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)saveDocumentTo:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)saveDocumentWithDelegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)runModalSavePanelForSaveOperation:(NSSaveOperationType)saveOperation delegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)prepareSavePanel:(nonnull NSSavePanel *)savePanel { AppKitPlaceholder(__func__); }
- (void)saveToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation delegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)saveToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation completionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (BOOL)canAsynchronouslyWriteToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation { AppKitPlaceholder(__func__); }
- (BOOL)checkAutosavingSafetyAndReturnError:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)scheduleAutosaving { AppKitPlaceholder(__func__); }
- (void)autosaveDocumentWithDelegate:(nullable id)delegate didAutosaveSelector:(nullable SEL)didAutosaveSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)autosaveWithImplicitCancellability:(BOOL)autosavingIsImplicitlyCancellable completionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
+ (BOOL)autosavesInPlace { AppKitPlaceholder(__func__); }
+ (BOOL)preservesVersions { AppKitPlaceholder(__func__); }
- (void)browseDocumentVersions:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)stopBrowsingVersionsWithCompletionHandler:(void (^ _Nullable __strong)(void))completionHandler { AppKitPlaceholder(__func__); }
+ (BOOL)autosavesDrafts { AppKitPlaceholder(__func__); }
- (void)canCloseDocumentWithDelegate:(nonnull id)delegate shouldCloseSelector:(nullable SEL)shouldCloseSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)close { AppKitPlaceholder(__func__); }
- (void)duplicateDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)duplicateDocumentWithDelegate:(nullable id)delegate didDuplicateSelector:(nullable SEL)didDuplicateSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)duplicateAndReturnError:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)renameDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveDocumentToUbiquityContainer:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveDocumentWithCompletionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)moveToURL:(nonnull NSURL *)url completionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)lockDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)unlockDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)lockDocumentWithCompletionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)lockWithCompletionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)unlockDocumentWithCompletionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)unlockWithCompletionHandler:(void (^ _Nullable __strong)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)runPageLayout:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)runModalPageLayoutWithPrintInfo:(nonnull NSPrintInfo *)printInfo delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)preparePageLayout:(nonnull NSPageLayout *)pageLayout { AppKitPlaceholder(__func__); }
- (BOOL)shouldChangePrintInfo:(nonnull NSPrintInfo *)newPrintInfo { AppKitPlaceholder(__func__); }
- (void)printDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)printDocumentWithSettings:(nonnull NSDictionary<NSPrintInfoAttributeKey,id> *)printSettings showPrintPanel:(BOOL)showPrintPanel delegate:(nullable id)delegate didPrintSelector:(nullable SEL)didPrintSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (nullable NSPrintOperation *)printOperationWithSettings:(nonnull NSDictionary<NSPrintInfoAttributeKey,id> *)printSettings error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)runModalPrintOperation:(nonnull NSPrintOperation *)printOperation delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)saveDocumentToPDF:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)shareDocumentWithSharingService:(nonnull NSSharingService *)sharingService completionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)prepareSharingServicePicker:(nonnull NSSharingServicePicker *)sharingServicePicker { AppKitPlaceholder(__func__); }
- (void)updateChangeCount:(NSDocumentChangeType)change { AppKitPlaceholder(__func__); }
- (nonnull id)changeCountTokenForSaveOperation:(NSSaveOperationType)saveOperation { AppKitPlaceholder(__func__); }
- (void)updateChangeCountWithToken:(nonnull id)changeCountToken forSaveOperation:(NSSaveOperationType)saveOperation { AppKitPlaceholder(__func__); }
- (void)presentError:(nonnull NSError *)error modalForWindow:(nonnull NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)presentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (nonnull NSError *)willPresentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (void)willNotPresentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (void)makeWindowControllers { AppKitPlaceholder(__func__); }
- (void)windowControllerWillLoadNib:(nonnull NSWindowController *)windowController { AppKitPlaceholder(__func__); }
- (void)windowControllerDidLoadNib:(nonnull NSWindowController *)windowController { AppKitPlaceholder(__func__); }
- (void)setWindow:(nullable NSWindow *)window { AppKitPlaceholder(__func__); }
- (void)addWindowController:(nonnull NSWindowController *)windowController { AppKitPlaceholder(__func__); }
- (void)removeWindowController:(nonnull NSWindowController *)windowController { AppKitPlaceholder(__func__); }
- (void)showWindows { AppKitPlaceholder(__func__); }
- (void)shouldCloseWindowController:(nonnull NSWindowController *)windowController delegate:(nullable id)delegate shouldCloseSelector:(nullable SEL)shouldCloseSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (nonnull NSString *)defaultDraftName { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)readableTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)writableTypes { AppKitPlaceholder(__func__); }
+ (BOOL)isNativeType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSString *> *)writableTypesForSaveOperation:(NSSaveOperationType)saveOperation { AppKitPlaceholder(__func__); }
- (nullable NSString *)fileNameExtensionForType:(nonnull NSString *)typeName saveOperation:(NSSaveOperationType)saveOperation { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
+ (BOOL)usesUbiquitousStorage { AppKitPlaceholder(__func__); }
- (void)relinquishPresentedItemToReader:(nonnull void (^)(void (^ _Nullable __strong)(void)))reader { AppKitPlaceholder(__func__); }
- (void)relinquishPresentedItemToWriter:(nonnull void (^)(void (^ _Nullable __strong)(void)))writer { AppKitPlaceholder(__func__); }
- (void)savePresentedItemChangesWithCompletionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)accommodatePresentedItemDeletionWithCompletionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)presentedItemDidMoveToURL:(nonnull NSURL *)newURL { AppKitPlaceholder(__func__); }
- (void)presentedItemDidChange { AppKitPlaceholder(__func__); }
- (void)presentedItemDidChangeUbiquityAttributes:(nonnull NSSet<NSURLResourceKey> *)attributes { AppKitPlaceholder(__func__); }
- (void)presentedItemDidGainVersion:(nonnull NSFileVersion *)version { AppKitPlaceholder(__func__); }
- (void)presentedItemDidLoseVersion:(nonnull NSFileVersion *)version { AppKitPlaceholder(__func__); }
- (void)presentedItemDidResolveConflictVersion:(nonnull NSFileVersion *)version { AppKitPlaceholder(__func__); }
- (NSOperationQueue *)presentedItemOperationQueue { AppKitPlaceholder(__func__); }
- (void)restoreUserActivityState:(nonnull NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
@end

@implementation NSColorList
+ (NSArray<NSColorList *> *)availableColorLists { AppKitPlaceholder(__func__); }
+ (nullable NSColorList *)colorListNamed:(nonnull NSColorListName)name { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSColorListName)name { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithName:(nonnull NSColorListName)name fromFile:(nullable NSString *)path { AppKitPlaceholder(__func__); }
- (void)setColor:(nonnull NSColor *)color forKey:(nonnull NSColorName)key { AppKitPlaceholder(__func__); }
- (void)insertColor:(nonnull NSColor *)color key:(nonnull NSColorName)key atIndex:(NSUInteger)loc { AppKitPlaceholder(__func__); }
- (void)removeColorWithKey:(nonnull NSColorName)key { AppKitPlaceholder(__func__); }
- (nullable NSColor *)colorWithKey:(nonnull NSColorName)key { AppKitPlaceholder(__func__); }
- (BOOL)writeToURL:(nullable NSURL *)url error:(NSError *__autoreleasing _Nullable * _Nullable)errPtr { AppKitPlaceholder(__func__); }
- (BOOL)writeToFile:(nullable NSString *)path { AppKitPlaceholder(__func__); }
- (void)removeFile { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSHelpManager
+ (NSHelpManager *)sharedHelpManager { AppKitPlaceholder(__func__); }
+ (BOOL)isContextHelpModeActive { AppKitPlaceholder(__func__); }
+ (void)setContextHelpModeActive:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)setContextHelp:(nonnull NSAttributedString *)attrString forObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)removeContextHelpForObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)contextHelpForObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (BOOL)showContextHelpForObject:(nonnull id)object locationHint:(NSPoint)pt { AppKitPlaceholder(__func__); }
- (void)openHelpAnchor:(nonnull NSHelpAnchorName)anchor inBook:(nullable NSHelpBookName)book { AppKitPlaceholder(__func__); }
- (void)findString:(nonnull NSString *)query inBook:(nullable NSHelpBookName)book { AppKitPlaceholder(__func__); }
- (BOOL)registerBooksInBundle:(nonnull NSBundle *)bundle { AppKitPlaceholder(__func__); }
@end

@implementation NSAlert
+ (nonnull NSAlert *)alertWithError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (nonnull NSButton *)addButtonWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)layout { AppKitPlaceholder(__func__); }
- (NSModalResponse)runModal { AppKitPlaceholder(__func__); }
- (void)beginSheetModalForWindow:(nonnull NSWindow *)sheetWindow completionHandler:(void (^ _Nullable __strong)(NSModalResponse))handler { AppKitPlaceholder(__func__); }
@end

@implementation NSAnimationContext
+ (void)runAnimationGroup:(nonnull void (^)(NSAnimationContext * _Nonnull __strong))changes completionHandler:(nullable void (^)(void))completionHandler { AppKitPlaceholder(__func__); }
+ (void)runAnimationGroup:(nonnull void (^)(NSAnimationContext * _Nonnull __strong))changes { AppKitPlaceholder(__func__); }
+ (void)beginGrouping { AppKitPlaceholder(__func__); }
+ (void)endGrouping { AppKitPlaceholder(__func__); }
+ (NSAnimationContext *)currentContext { AppKitPlaceholder(__func__); }
@end

@implementation NSBackgroundExtensionView
@end

@implementation NSBox
- (void)sizeToFit { AppKitPlaceholder(__func__); }
- (void)setFrameFromContentFrame:(NSRect)contentFrame { AppKitPlaceholder(__func__); }
@end

@implementation NSUserInterfaceCompressionOptions
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCompressionOptions:(nonnull NSSet<NSUserInterfaceCompressionOptions *> *)options { AppKitPlaceholder(__func__); }
- (BOOL)containsOptions:(nonnull NSUserInterfaceCompressionOptions *)options { AppKitPlaceholder(__func__); }
- (BOOL)intersectsOptions:(nonnull NSUserInterfaceCompressionOptions *)options { AppKitPlaceholder(__func__); }
- (nonnull NSUserInterfaceCompressionOptions *)optionsByAddingOptions:(nonnull NSUserInterfaceCompressionOptions *)options { AppKitPlaceholder(__func__); }
- (nonnull NSUserInterfaceCompressionOptions *)optionsByRemovingOptions:(nonnull NSUserInterfaceCompressionOptions *)options { AppKitPlaceholder(__func__); }
+ (NSUserInterfaceCompressionOptions *)hideImagesOption { AppKitPlaceholder(__func__); }
+ (NSUserInterfaceCompressionOptions *)hideTextOption { AppKitPlaceholder(__func__); }
+ (NSUserInterfaceCompressionOptions *)reduceMetricsOption { AppKitPlaceholder(__func__); }
+ (NSUserInterfaceCompressionOptions *)breakEqualWidthsOption { AppKitPlaceholder(__func__); }
+ (NSUserInterfaceCompressionOptions *)standardOptions { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSTouchBarItem
- (nonnull instancetype)initWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTouchBar
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable __kindof NSTouchBarItem *)itemForIdentifier:(nonnull NSTouchBarItemIdentifier)identifier { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticCustomizeTouchBarMenuItemEnabled { AppKitPlaceholder(__func__); }
+ (void)setAutomaticCustomizeTouchBarMenuItemEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSCandidateListTouchBarItem
- (void)updateWithInsertionPointVisibility:(BOOL)isVisible { AppKitPlaceholder(__func__); }
- (void)setCandidates:(nonnull NSArray<id> *)candidates forSelectedRange:(NSRange)selectedRange inString:(nullable NSString *)originalString { AppKitPlaceholder(__func__); }
@end

@implementation NSClipView
- (void)viewFrameChanged:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)viewBoundsChanged:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (BOOL)autoscroll:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)scrollToPoint:(NSPoint)newOrigin { AppKitPlaceholder(__func__); }
- (NSRect)constrainBoundsRect:(NSRect)proposedBounds { AppKitPlaceholder(__func__); }
@end

@implementation NSPopover
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)showRelativeToRect:(NSRect)positioningRect ofView:(nonnull NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge { AppKitPlaceholder(__func__); }
- (void)showRelativeToToolbarItem:(nonnull NSToolbarItem *)toolbarItem __attribute__((swift_name("show(relativeTo:)"))) { AppKitPlaceholder(__func__); }
- (void)performClose:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)close { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
@end

@implementation NSStoryboard
+ (NSStoryboard *)mainStoryboard { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)storyboardWithName:(nonnull NSStoryboardName)name bundle:(nullable NSBundle *)storyboardBundleOrNil { AppKitPlaceholder(__func__); }
- (nullable id)instantiateInitialController { AppKitPlaceholder(__func__); }
- (nullable id)instantiateInitialControllerWithCreator:(nullable NSStoryboardControllerCreator)block { AppKitPlaceholder(__func__); }
- (nonnull id)instantiateControllerWithIdentifier:(nonnull NSStoryboardSceneIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nonnull id)instantiateControllerWithIdentifier:(nonnull NSStoryboardSceneIdentifier)identifier creator:(nullable NSStoryboardControllerCreator)block { AppKitPlaceholder(__func__); }
@end

@implementation NSStoryboardSegue
+ (nonnull instancetype)segueWithIdentifier:(nonnull NSStoryboardSegueIdentifier)identifier source:(nonnull id)sourceController destination:(nonnull id)destinationController performHandler:(nonnull void (^)(void))performHandler { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSStoryboardSegueIdentifier)identifier source:(nonnull id)sourceController destination:(nonnull id)destinationController { AppKitPlaceholder(__func__); }
- (void)perform { AppKitPlaceholder(__func__); }
@end

@implementation NSViewController
- (nonnull instancetype)initWithNibName:(nullable NSNibName)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)loadView { AppKitPlaceholder(__func__); }
- (void)loadViewIfNeeded { AppKitPlaceholder(__func__); }
- (void)commitEditingWithDelegate:(nullable id)delegate didCommitSelector:(nullable SEL)didCommitSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)commitEditing { AppKitPlaceholder(__func__); }
- (void)discardEditing { AppKitPlaceholder(__func__); }
- (void)viewDidLoad { AppKitPlaceholder(__func__); }
- (void)viewWillAppear { AppKitPlaceholder(__func__); }
- (void)viewDidAppear { AppKitPlaceholder(__func__); }
- (void)viewWillDisappear { AppKitPlaceholder(__func__); }
- (void)viewDidDisappear { AppKitPlaceholder(__func__); }
- (void)updateViewConstraints { AppKitPlaceholder(__func__); }
- (void)viewWillLayout { AppKitPlaceholder(__func__); }
- (void)viewDidLayout { AppKitPlaceholder(__func__); }
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewItem
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionView
- (void)reloadData { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForSupplementaryElementOfKind:(nonnull NSCollectionViewSupplementaryElementKind)kind atIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (NSRect)frameForItemAtIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)frameForItemAtIndex:(NSUInteger)index withNumberOfItems:(NSUInteger)numberOfItems { AppKitPlaceholder(__func__); }
- (NSInteger)numberOfItemsInSection:(NSInteger)section { AppKitPlaceholder(__func__); }
- (void)selectItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths scrollPosition:(NSCollectionViewScrollPosition)scrollPosition { AppKitPlaceholder(__func__); }
- (void)deselectItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)selectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)deselectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)registerClass:(nullable Class)itemClass forItemWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forItemWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)registerClass:(nullable Class)viewClass forSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)kind withIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)kind withIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nonnull __kindof NSCollectionViewItem *)makeItemWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier forIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nonnull __kindof NSView *)makeSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind withIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier forIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewItem *)itemAtIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewItem *)itemAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSCollectionViewItem *> *)visibleItems { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsForVisibleItems { AppKitPlaceholder(__func__); }
- (nullable NSIndexPath *)indexPathForItem:(nonnull NSCollectionViewItem *)item { AppKitPlaceholder(__func__); }
- (nullable NSIndexPath *)indexPathForItemAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (nullable NSView<NSCollectionViewElement> *)supplementaryViewForElementKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSView<NSCollectionViewElement> *> *)visibleSupplementaryViewsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsForVisibleSupplementaryElementsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (void)insertSections:(nonnull NSIndexSet *)sections { AppKitPlaceholder(__func__); }
- (void)deleteSections:(nonnull NSIndexSet *)sections { AppKitPlaceholder(__func__); }
- (void)reloadSections:(nonnull NSIndexSet *)sections { AppKitPlaceholder(__func__); }
- (void)moveSection:(NSInteger)section toSection:(NSInteger)newSection { AppKitPlaceholder(__func__); }
- (void)insertItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)deleteItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)reloadItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)moveItemAtIndexPath:(nonnull NSIndexPath *)indexPath toIndexPath:(nonnull NSIndexPath *)newIndexPath { AppKitPlaceholder(__func__); }
- (void)performBatchUpdates:(void (^ _Nullable __strong)(void))updates completionHandler:(void (^ _Nullable __strong)(BOOL))completionHandler { AppKitPlaceholder(__func__); }
- (void)toggleSectionCollapse:(nonnull id)sender { AppKitPlaceholder(__func__); }
- (void)scrollToItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths scrollPosition:(NSCollectionViewScrollPosition)scrollPosition { AppKitPlaceholder(__func__); }
- (void)setDraggingSourceOperationMask:(NSDragOperation)dragOperationMask forLocal:(BOOL)localDestination { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)draggingImageForItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths withEvent:(nonnull NSEvent *)event offset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)draggingImageForItemsAtIndexes:(nonnull NSIndexSet *)indexes withEvent:(nonnull NSEvent *)event offset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewLayoutAttributes
+ (nonnull instancetype)layoutAttributesForItemWithIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAttributesForInterItemGapBeforeIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAttributesForSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind withIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAttributesForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)decorationViewKind withIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewUpdateItem
@end

@implementation NSCollectionViewLayoutInvalidationContext
- (void)invalidateItemsAtIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)invalidateSupplementaryElementsOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)invalidateDecorationElementsOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPaths:(nonnull NSSet<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewLayout
- (void)invalidateLayout { AppKitPlaceholder(__func__); }
- (void)invalidateLayoutWithContext:(nonnull NSCollectionViewLayoutInvalidationContext *)context { AppKitPlaceholder(__func__); }
- (void)registerClass:(nullable Class)viewClass forDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewFlowLayoutInvalidationContext
@end

@implementation NSCollectionViewFlowLayout
- (BOOL)sectionAtIndexIsCollapsed:(NSUInteger)sectionIndex { AppKitPlaceholder(__func__); }
- (void)collapseSectionAtIndex:(NSUInteger)sectionIndex { AppKitPlaceholder(__func__); }
- (void)expandSectionAtIndex:(NSUInteger)sectionIndex { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewCompositionalLayoutConfiguration
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewCompositionalLayout
- (nonnull instancetype)initWithSection:(nonnull NSCollectionLayoutSection *)section { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSection:(nonnull NSCollectionLayoutSection *)section configuration:(nonnull NSCollectionViewCompositionalLayoutConfiguration *)configuration { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSectionProvider:(nonnull NSCollectionViewCompositionalLayoutSectionProvider)sectionProvider { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSectionProvider:(nonnull NSCollectionViewCompositionalLayoutSectionProvider)sectionProvider configuration:(nonnull NSCollectionViewCompositionalLayoutConfiguration *)configuration { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSection
+ (nonnull instancetype)sectionWithGroup:(nonnull NSCollectionLayoutGroup *)group { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutItem
+ (nonnull instancetype)itemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)itemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize supplementaryItems:(nonnull NSArray<NSCollectionLayoutSupplementaryItem *> *)supplementaryItems { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutGroupCustomItem
+ (nonnull instancetype)customItemWithFrame:(NSRect)frame { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)customItemWithFrame:(NSRect)frame zIndex:(NSInteger)zIndex { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutGroup
+ (nonnull instancetype)horizontalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitem:(nonnull NSCollectionLayoutItem *)subitem count:(NSInteger)count { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)horizontalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitems:(nonnull NSArray<NSCollectionLayoutItem *> *)subitems { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)verticalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitem:(nonnull NSCollectionLayoutItem *)subitem count:(NSInteger)count { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)verticalGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize subitems:(nonnull NSArray<NSCollectionLayoutItem *> *)subitems { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)customGroupWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize itemProvider:(nonnull NSCollectionLayoutGroupCustomItemProvider)itemProvider { AppKitPlaceholder(__func__); }
- (nonnull NSString *)visualDescription { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutDimension
+ (nonnull instancetype)fractionalWidthDimension:(CGFloat)fractionalWidth { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)fractionalHeightDimension:(CGFloat)fractionalHeight { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)absoluteDimension:(CGFloat)absoluteDimension { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)estimatedDimension:(CGFloat)estimatedDimension { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSize
+ (nonnull instancetype)sizeWithWidthDimension:(nonnull NSCollectionLayoutDimension *)width heightDimension:(nonnull NSCollectionLayoutDimension *)height { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSpacing
+ (nonnull instancetype)flexibleSpacing:(CGFloat)flexibleSpacing { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)fixedSpacing:(CGFloat)fixedSpacing { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutEdgeSpacing
+ (nonnull instancetype)spacingForLeading:(nullable NSCollectionLayoutSpacing *)leading top:(nullable NSCollectionLayoutSpacing *)top trailing:(nullable NSCollectionLayoutSpacing *)trailing bottom:(nullable NSCollectionLayoutSpacing *)bottom { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutSupplementaryItem
+ (nonnull instancetype)supplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind containerAnchor:(nonnull NSCollectionLayoutAnchor *)containerAnchor { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)supplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind containerAnchor:(nonnull NSCollectionLayoutAnchor *)containerAnchor itemAnchor:(nonnull NSCollectionLayoutAnchor *)itemAnchor { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutBoundarySupplementaryItem
+ (nonnull instancetype)boundarySupplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind alignment:(NSRectAlignment)alignment { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)boundarySupplementaryItemWithLayoutSize:(nonnull NSCollectionLayoutSize *)layoutSize elementKind:(nonnull NSString *)elementKind alignment:(NSRectAlignment)alignment absoluteOffset:(NSPoint)absoluteOffset { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutDecorationItem
+ (nonnull instancetype)backgroundDecorationItemWithElementKind:(nonnull NSString *)elementKind { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionLayoutAnchor
+ (nonnull instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges absoluteOffset:(NSPoint)absoluteOffset { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)layoutAnchorWithEdges:(NSDirectionalRectEdge)edges fractionalOffset:(NSPoint)fractionalOffset { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewGridLayout
@end

@implementation NSCollectionViewTransitionLayout
- (nonnull instancetype)initWithCurrentLayout:(nonnull NSCollectionViewLayout *)currentLayout nextLayout:(nonnull NSCollectionViewLayout *)newLayout { AppKitPlaceholder(__func__); }
- (void)updateValue:(CGFloat)value forAnimatedKey:(nonnull NSCollectionViewTransitionLayoutAnimatedKey)key { AppKitPlaceholder(__func__); }
- (CGFloat)valueForAnimatedKey:(nonnull NSCollectionViewTransitionLayoutAnimatedKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSColorSampler
- (void)showSamplerWithSelectionHandler:(nonnull void (^)(NSColor * _Nullable __strong))selectionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSDiffableDataSourceSnapshot
- (NSInteger)numberOfItemsInSection:(nonnull id)sectionIdentifier { AppKitPlaceholder(__func__); }
- (nonnull NSArray<id> *)itemIdentifiersInSectionWithIdentifier:(nonnull id)sectionIdentifier { AppKitPlaceholder(__func__); }
- (nullable id)sectionIdentifierForSectionContainingItemIdentifier:(nonnull id)itemIdentifier { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemIdentifier:(nonnull id)itemIdentifier { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfSectionIdentifier:(nonnull id)sectionIdentifier { AppKitPlaceholder(__func__); }
- (void)appendItemsWithIdentifiers:(nonnull NSArray<id> *)identifiers { AppKitPlaceholder(__func__); }
- (void)appendItemsWithIdentifiers:(nonnull NSArray<id> *)identifiers intoSectionWithIdentifier:(nonnull id)sectionIdentifier { AppKitPlaceholder(__func__); }
- (void)insertItemsWithIdentifiers:(nonnull NSArray<id> *)identifiers beforeItemWithIdentifier:(nonnull id)itemIdentifier { AppKitPlaceholder(__func__); }
- (void)insertItemsWithIdentifiers:(nonnull NSArray<id> *)identifiers afterItemWithIdentifier:(nonnull id)itemIdentifier { AppKitPlaceholder(__func__); }
- (void)deleteItemsWithIdentifiers:(nonnull NSArray<id> *)identifiers { AppKitPlaceholder(__func__); }
- (void)deleteAllItems { AppKitPlaceholder(__func__); }
- (void)moveItemWithIdentifier:(nonnull id)fromIdentifier beforeItemWithIdentifier:(nonnull id)toIdentifier { AppKitPlaceholder(__func__); }
- (void)moveItemWithIdentifier:(nonnull id)fromIdentifier afterItemWithIdentifier:(nonnull id)toIdentifier { AppKitPlaceholder(__func__); }
- (void)reloadItemsWithIdentifiers:(nonnull NSArray<id> *)identifiers { AppKitPlaceholder(__func__); }
- (void)appendSectionsWithIdentifiers:(nonnull NSArray<id> *)sectionIdentifiers { AppKitPlaceholder(__func__); }
- (void)insertSectionsWithIdentifiers:(nonnull NSArray<id> *)sectionIdentifiers beforeSectionWithIdentifier:(nonnull id)toSectionIdentifier { AppKitPlaceholder(__func__); }
- (void)insertSectionsWithIdentifiers:(nonnull NSArray<id> *)sectionIdentifiers afterSectionWithIdentifier:(nonnull id)toSectionIdentifier { AppKitPlaceholder(__func__); }
- (void)deleteSectionsWithIdentifiers:(nonnull NSArray<id> *)sectionIdentifiers { AppKitPlaceholder(__func__); }
- (void)moveSectionWithIdentifier:(nonnull id)fromSectionIdentifier beforeSectionWithIdentifier:(nonnull id)toSectionIdentifier { AppKitPlaceholder(__func__); }
- (void)moveSectionWithIdentifier:(nonnull id)fromSectionIdentifier afterSectionWithIdentifier:(nonnull id)toSectionIdentifier { AppKitPlaceholder(__func__); }
- (void)reloadSectionsWithIdentifiers:(nonnull NSArray<id> *)sectionIdentifiers { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewDiffableDataSource
- (nonnull instancetype)initWithCollectionView:(nonnull NSCollectionView *)collectionView itemProvider:(nonnull NSCollectionViewDiffableDataSourceItemProvider)itemProvider { AppKitPlaceholder(__func__); }
- (nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot { AppKitPlaceholder(__func__); }
- (void)applySnapshot:(nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot animatingDifferences:(BOOL)animatingDifferences { AppKitPlaceholder(__func__); }
- (nullable id)itemIdentifierForIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSIndexPath *)indexPathForItemIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
- (NSInteger)collectionView:(nonnull NSCollectionView *)collectionView numberOfItemsInSection:(NSInteger)section { AppKitPlaceholder(__func__); }
- (nonnull NSCollectionViewItem *)collectionView:(nonnull NSCollectionView *)collectionView itemForRepresentedObjectAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
@end

@implementation NSDockTile
- (void)display { AppKitPlaceholder(__func__); }
@end

@implementation NSFontDescriptor
- (nullable id)objectForKey:(nonnull NSFontDescriptorAttributeName)attribute { AppKitPlaceholder(__func__); }
+ (nonnull NSFontDescriptor *)fontDescriptorWithFontAttributes:(nullable NSDictionary<NSFontDescriptorAttributeName,id> *)attributes { AppKitPlaceholder(__func__); }
+ (nonnull NSFontDescriptor *)fontDescriptorWithName:(nonnull NSString *)fontName size:(CGFloat)size { AppKitPlaceholder(__func__); }
+ (nonnull NSFontDescriptor *)fontDescriptorWithName:(nonnull NSString *)fontName matrix:(nonnull NSAffineTransform *)matrix { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithFontAttributes:(nullable NSDictionary<NSFontDescriptorAttributeName,id> *)attributes { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSFontDescriptor *> *)matchingFontDescriptorsWithMandatoryKeys:(nullable NSSet<NSFontDescriptorAttributeName> *)mandatoryKeys { AppKitPlaceholder(__func__); }
- (nullable NSFontDescriptor *)matchingFontDescriptorWithMandatoryKeys:(nullable NSSet<NSFontDescriptorAttributeName> *)mandatoryKeys { AppKitPlaceholder(__func__); }
- (nonnull NSFontDescriptor *)fontDescriptorByAddingAttributes:(nonnull NSDictionary<NSFontDescriptorAttributeName,id> *)attributes { AppKitPlaceholder(__func__); }
- (nonnull NSFontDescriptor *)fontDescriptorWithSymbolicTraits:(NSFontDescriptorSymbolicTraits)symbolicTraits { AppKitPlaceholder(__func__); }
- (nonnull NSFontDescriptor *)fontDescriptorWithSize:(CGFloat)newPointSize { AppKitPlaceholder(__func__); }
- (nonnull NSFontDescriptor *)fontDescriptorWithMatrix:(nonnull NSAffineTransform *)matrix { AppKitPlaceholder(__func__); }
- (nonnull NSFontDescriptor *)fontDescriptorWithFace:(nonnull NSString *)newFace { AppKitPlaceholder(__func__); }
- (nonnull NSFontDescriptor *)fontDescriptorWithFamily:(nonnull NSString *)newFamily { AppKitPlaceholder(__func__); }
- (nullable instancetype)fontDescriptorWithDesign:(nonnull NSFontDescriptorSystemDesign)design { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSFontAssetRequest
- (nonnull instancetype)initWithFontDescriptors:(nonnull NSArray<NSFontDescriptor *> *)fontDescriptors options:(NSFontAssetRequestOptions)options { AppKitPlaceholder(__func__); }
- (void)downloadFontAssetsWithCompletionHandler:(nonnull BOOL (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSFontCollection
+ (nonnull NSFontCollection *)fontCollectionWithDescriptors:(nonnull NSArray<NSFontDescriptor *> *)queryDescriptors { AppKitPlaceholder(__func__); }
+ (NSFontCollection *)fontCollectionWithAllAvailableDescriptors { AppKitPlaceholder(__func__); }
+ (nullable NSFontCollection *)fontCollectionWithLocale:(nonnull NSLocale *)locale { AppKitPlaceholder(__func__); }
+ (BOOL)showFontCollection:(nonnull NSFontCollection *)collection withName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
+ (BOOL)hideFontCollectionWithName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
+ (BOOL)renameFontCollectionWithName:(nonnull NSFontCollectionName)oldName visibility:(NSFontCollectionVisibility)visibility toName:(nonnull NSFontCollectionName)newName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
+ (NSArray<NSFontCollectionName> *)allFontCollectionNames { AppKitPlaceholder(__func__); }
+ (nullable NSFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name { AppKitPlaceholder(__func__); }
+ (nullable NSFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSFontDescriptor *> *)matchingDescriptorsWithOptions:(nullable NSDictionary<NSFontCollectionMatchingOptionKey,NSNumber *> *)options { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSFontDescriptor *> *)matchingDescriptorsForFamily:(nonnull NSString *)family { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSFontDescriptor *> *)matchingDescriptorsForFamily:(nonnull NSString *)family options:(nullable NSDictionary<NSFontCollectionMatchingOptionKey,NSNumber *> *)options { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSMutableFontCollection
+ (nonnull NSMutableFontCollection *)fontCollectionWithDescriptors:(nonnull NSArray<NSFontDescriptor *> *)queryDescriptors { AppKitPlaceholder(__func__); }
+ (NSMutableFontCollection *)fontCollectionWithAllAvailableDescriptors { AppKitPlaceholder(__func__); }
+ (nonnull NSMutableFontCollection *)fontCollectionWithLocale:(nonnull NSLocale *)locale { AppKitPlaceholder(__func__); }
+ (nullable NSMutableFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name { AppKitPlaceholder(__func__); }
+ (nullable NSMutableFontCollection *)fontCollectionWithName:(nonnull NSFontCollectionName)name visibility:(NSFontCollectionVisibility)visibility { AppKitPlaceholder(__func__); }
- (void)addQueryForDescriptors:(nonnull NSArray<NSFontDescriptor *> *)descriptors { AppKitPlaceholder(__func__); }
- (void)removeQueryForDescriptors:(nonnull NSArray<NSFontDescriptor *> *)descriptors { AppKitPlaceholder(__func__); }
@end

@implementation NSFontManager
+ (void)setFontPanelFactory:(nullable Class)factoryId { AppKitPlaceholder(__func__); }
+ (void)setFontManagerFactory:(nullable Class)factoryId { AppKitPlaceholder(__func__); }
+ (NSFontManager *)sharedFontManager { AppKitPlaceholder(__func__); }
- (void)setSelectedFont:(nonnull NSFont *)fontObj isMultiple:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)setFontMenu:(nonnull NSMenu *)newMenu { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)fontMenu:(BOOL)create { AppKitPlaceholder(__func__); }
- (nullable NSFontPanel *)fontPanel:(BOOL)create { AppKitPlaceholder(__func__); }
- (nullable NSFont *)fontWithFamily:(nonnull NSString *)family traits:(NSFontTraitMask)traits weight:(NSInteger)weight size:(CGFloat)size { AppKitPlaceholder(__func__); }
- (NSFontTraitMask)traitsOfFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (NSInteger)weightOfFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSArray *> *)availableMembersOfFontFamily:(nonnull NSString *)fam { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)convertFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)convertFont:(nonnull NSFont *)fontObj toSize:(CGFloat)size { AppKitPlaceholder(__func__); }
- (nullable NSFont *)convertFont:(nonnull NSFont *)fontObj toFace:(nonnull NSString *)typeface { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)convertFont:(nonnull NSFont *)fontObj toFamily:(nonnull NSString *)family { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)convertFont:(nonnull NSFont *)fontObj toHaveTrait:(NSFontTraitMask)trait { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)convertFont:(nonnull NSFont *)fontObj toNotHaveTrait:(NSFontTraitMask)trait { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)convertWeight:(BOOL)upFlag ofFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (BOOL)sendAction { AppKitPlaceholder(__func__); }
- (nonnull NSString *)localizedNameForFamily:(nonnull NSString *)family face:(nullable NSString *)faceKey { AppKitPlaceholder(__func__); }
- (void)setSelectedAttributes:(nonnull NSDictionary<NSString *,id> *)attributes isMultiple:(BOOL)flag { AppKitPlaceholder(__func__); }
- (nonnull NSDictionary<NSString *,id> *)convertAttributes:(nonnull NSDictionary<NSString *,id> *)attributes { AppKitPlaceholder(__func__); }
- (nullable NSArray *)availableFontNamesMatchingFontDescriptor:(nonnull NSFontDescriptor *)descriptor { AppKitPlaceholder(__func__); }
- (nullable NSArray *)fontDescriptorsInCollection:(nonnull NSString *)collectionNames { AppKitPlaceholder(__func__); }
- (BOOL)addCollection:(nonnull NSString *)collectionName options:(NSFontCollectionOptions)collectionOptions { AppKitPlaceholder(__func__); }
- (BOOL)removeCollection:(nonnull NSString *)collectionName { AppKitPlaceholder(__func__); }
- (void)addFontDescriptors:(nonnull NSArray *)descriptors toCollection:(nonnull NSString *)collectionName { AppKitPlaceholder(__func__); }
- (void)removeFontDescriptor:(nonnull NSFontDescriptor *)descriptor fromCollection:(nonnull NSString *)collection { AppKitPlaceholder(__func__); }
- (NSFontTraitMask)convertFontTraits:(NSFontTraitMask)traits { AppKitPlaceholder(__func__); }
@end

@implementation NSPanel
@end

@implementation NSFontPanel
+ (NSFontPanel *)sharedFontPanel { AppKitPlaceholder(__func__); }
+ (BOOL)sharedFontPanelExists { AppKitPlaceholder(__func__); }
- (void)setPanelFont:(nonnull NSFont *)fontObj isMultiple:(BOOL)flag { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)panelConvertFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (void)reloadDefaultFontFamilies { AppKitPlaceholder(__func__); }
@end

@implementation NSMatrix
- (nonnull instancetype)initWithFrame:(NSRect)frameRect mode:(NSMatrixMode)mode prototype:(nonnull NSCell *)cell numberOfRows:(NSInteger)rowsHigh numberOfColumns:(NSInteger)colsWide { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithFrame:(NSRect)frameRect mode:(NSMatrixMode)mode cellClass:(nullable Class)factoryId numberOfRows:(NSInteger)rowsHigh numberOfColumns:(NSInteger)colsWide { AppKitPlaceholder(__func__); }
- (nonnull NSCell *)makeCellAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)sendAction:(nonnull SEL)selector to:(nonnull id)object forAllCells:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)sortUsingSelector:(nonnull SEL)comparator { AppKitPlaceholder(__func__); }
- (void)sortUsingFunction:(nonnull NSInteger (*)(id _Nonnull __strong, id _Nonnull __strong, void * _Nullable))compare context:(nullable void *)context { AppKitPlaceholder(__func__); }
@dynamic selectedCell;
- (void)setSelectionFrom:(NSInteger)startPos to:(NSInteger)endPos anchor:(NSInteger)anchorPos highlight:(BOOL)lit { AppKitPlaceholder(__func__); }
- (void)deselectSelectedCell { AppKitPlaceholder(__func__); }
- (void)deselectAllCells { AppKitPlaceholder(__func__); }
- (void)selectCellAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)selectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)selectCellWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)setScrollable:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)setState:(NSInteger)value atRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)getNumberOfRows:(nullable NSInteger *)rowCount columns:(nullable NSInteger *)colCount { AppKitPlaceholder(__func__); }
- (nullable __kindof NSCell *)cellAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (NSRect)cellFrameAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (BOOL)getRow:(nonnull NSInteger *)row column:(nonnull NSInteger *)col ofCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (BOOL)getRow:(nonnull NSInteger *)row column:(nonnull NSInteger *)col forPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (void)renewRows:(NSInteger)newRows columns:(NSInteger)newCols { AppKitPlaceholder(__func__); }
- (void)putCell:(nonnull NSCell *)newCell atRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)addRow { AppKitPlaceholder(__func__); }
- (void)addRowWithCells:(nonnull NSArray<NSCell *> *)newCells { AppKitPlaceholder(__func__); }
- (void)insertRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (void)insertRow:(NSInteger)row withCells:(nullable NSArray<NSCell *> *)newCells { AppKitPlaceholder(__func__); }
- (void)removeRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (void)addColumn { AppKitPlaceholder(__func__); }
- (void)addColumnWithCells:(nonnull NSArray<NSCell *> *)newCells { AppKitPlaceholder(__func__); }
- (void)insertColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)insertColumn:(NSInteger)column withCells:(nullable NSArray<NSCell *> *)newCells { AppKitPlaceholder(__func__); }
- (void)removeColumn:(NSInteger)col { AppKitPlaceholder(__func__); }
- (nullable __kindof NSCell *)cellWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)sizeToCells { AppKitPlaceholder(__func__); }
- (void)setValidateSize:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)drawCellAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)highlightCell:(BOOL)flag atRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)scrollCellToVisibleAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (BOOL)sendAction { AppKitPlaceholder(__func__); }
- (void)sendDoubleAction { AppKitPlaceholder(__func__); }
- (BOOL)textShouldBeginEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (BOOL)textShouldEndEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (void)textDidBeginEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidEndEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidChange:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)selectText:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nullable __kindof NSCell *)selectTextAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)resetCursorRects { AppKitPlaceholder(__func__); }
- (void)setToolTip:(nullable NSString *)toolTipString forCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (nullable NSString *)toolTipForCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSForm
- (NSInteger)indexOfSelectedItem { AppKitPlaceholder(__func__); }
- (void)setEntryWidth:(CGFloat)width { AppKitPlaceholder(__func__); }
- (void)setInterlineSpacing:(CGFloat)spacing { AppKitPlaceholder(__func__); }
- (void)setBordered:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)setBezeled:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)setTitleAlignment:(NSTextAlignment)mode { AppKitPlaceholder(__func__); }
- (void)setTextAlignment:(NSTextAlignment)mode { AppKitPlaceholder(__func__); }
- (void)setTitleFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (void)setTextFont:(nonnull NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (null_unspecified id)cellAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)drawCellAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nonnull NSFormCell *)addEntry:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (null_unspecified NSFormCell *)insertEntry:(nonnull NSString *)title atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeEntryAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfCellWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)selectTextAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)setTitleBaseWritingDirection:(NSWritingDirection)writingDirection { AppKitPlaceholder(__func__); }
- (void)setTextBaseWritingDirection:(NSWritingDirection)writingDirection { AppKitPlaceholder(__func__); }
- (void)setPreferredTextFieldWidth:(CGFloat)preferredWidth { AppKitPlaceholder(__func__); }
- (CGFloat)preferredTextFieldWidth { AppKitPlaceholder(__func__); }
@end

@implementation NSFormCell
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (CGFloat)titleWidth:(NSSize)size { AppKitPlaceholder(__func__); }
@dynamic title;
@end

@implementation NSGlassEffectView
@end

@implementation NSGlassEffectContainerView
@end

@implementation NSMenuItemBadge
+ (nonnull instancetype)updatesWithCount:(NSInteger)itemCount __attribute__((swift_name("updates(count:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)newItemsWithCount:(NSInteger)itemCount __attribute__((swift_name("newItems(count:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)alertsWithCount:(NSInteger)itemCount __attribute__((swift_name("alerts(count:)"))) { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCount:(NSInteger)itemCount type:(NSMenuItemBadgeType)type { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCount:(NSInteger)itemCount __attribute__((swift_name("init(count:)"))) { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithString:(nonnull NSString *)string __attribute__((swift_name("init(string:)"))) { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSBrowser
- (void)loadColumnZero { AppKitPlaceholder(__func__); }
- (void)setCellClass:(nonnull Class)factoryId { AppKitPlaceholder(__func__); }
- (nullable id)itemAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable id)itemAtRow:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nonnull NSIndexPath *)indexPathForColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (BOOL)isLeafItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (void)reloadDataForRowIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nullable id)parentForItemsInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)scrollRowToVisible:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)setTitle:(nonnull NSString *)string ofColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nullable NSString *)titleOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (BOOL)setPath:(nonnull NSString *)path { AppKitPlaceholder(__func__); }
- (nonnull NSString *)path { AppKitPlaceholder(__func__); }
- (nonnull NSString *)pathToColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
@dynamic selectedCell;
- (nullable id)selectedCellInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)selectRow:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSInteger)selectedRowInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)selectRowIndexes:(nonnull NSIndexSet *)indexes inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (nullable NSIndexSet *)selectedRowIndexesInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)reloadColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)validateVisibleColumns { AppKitPlaceholder(__func__); }
- (void)scrollColumnsRightBy:(NSInteger)shiftAmount { AppKitPlaceholder(__func__); }
- (void)scrollColumnsLeftBy:(NSInteger)shiftAmount { AppKitPlaceholder(__func__); }
- (void)scrollColumnToVisible:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)addColumn { AppKitPlaceholder(__func__); }
- (nullable id)loadedCellAtRow:(NSInteger)row column:(NSInteger)col { AppKitPlaceholder(__func__); }
- (void)selectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)tile { AppKitPlaceholder(__func__); }
- (void)doClick:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)doDoubleClick:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)sendAction { AppKitPlaceholder(__func__); }
- (NSRect)titleFrameOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)drawTitleOfColumn:(NSInteger)column inRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)frameOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSRect)frameOfInsideOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSRect)frameOfRow:(NSInteger)row inColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (BOOL)getRow:(nullable NSInteger *)row column:(nullable NSInteger *)column forPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (CGFloat)columnWidthForColumnContentWidth:(CGFloat)columnContentWidth { AppKitPlaceholder(__func__); }
- (CGFloat)columnContentWidthForColumnWidth:(CGFloat)columnWidth { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)columnWidth ofColumn:(NSInteger)columnIndex { AppKitPlaceholder(__func__); }
- (CGFloat)widthOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)noteHeightOfRowsWithIndexesChanged:(nonnull NSIndexSet *)indexSet inColumn:(NSInteger)columnIndex { AppKitPlaceholder(__func__); }
- (void)setDefaultColumnWidth:(CGFloat)columnWidth { AppKitPlaceholder(__func__); }
- (CGFloat)defaultColumnWidth { AppKitPlaceholder(__func__); }
+ (void)removeSavedColumnsWithAutosaveName:(nonnull NSBrowserColumnsAutosaveName)name { AppKitPlaceholder(__func__); }
- (BOOL)canDragRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column withEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (nullable NSImage *)draggingImageForRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes inColumn:(NSInteger)column withEvent:(nonnull NSEvent *)event offset:(nullable NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal { AppKitPlaceholder(__func__); }
- (void)editItemAtIndexPath:(nonnull NSIndexPath *)indexPath withEvent:(nullable NSEvent *)event select:(BOOL)select { AppKitPlaceholder(__func__); }
@end

@implementation NSBrowserCell
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (NSImage *)branchImage { AppKitPlaceholder(__func__); }
+ (NSImage *)highlightedBranchImage { AppKitPlaceholder(__func__); }
- (nullable NSColor *)highlightColorInView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)reset { AppKitPlaceholder(__func__); }
- (void)set { AppKitPlaceholder(__func__); }
@dynamic image;
@end

@implementation NSCachedImageRep
- (id)initWithWindow:(NSWindow *)win rect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (id)initWithSize:(NSSize)size depth:(NSWindowDepth)depth separate:(BOOL)flag alpha:(BOOL)alpha { AppKitPlaceholder(__func__); }
- (NSWindow *)window { AppKitPlaceholder(__func__); }
- (NSRect)rect { AppKitPlaceholder(__func__); }
@end

@implementation NSCIImageRep
+ (nonnull instancetype)imageRepWithCIImage:(nonnull CIImage *)image { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)image { AppKitPlaceholder(__func__); }
@end

@implementation NSColorPanel
+ (NSColorPanel *)sharedColorPanel { AppKitPlaceholder(__func__); }
+ (BOOL)sharedColorPanelExists { AppKitPlaceholder(__func__); }
+ (void)setPickerMask:(NSColorPanelOptions)mask { AppKitPlaceholder(__func__); }
+ (void)setPickerMode:(NSColorPanelMode)mode { AppKitPlaceholder(__func__); }
+ (BOOL)dragColor:(nonnull NSColor *)color withEvent:(nonnull NSEvent *)event fromView:(nonnull NSView *)sourceView { AppKitPlaceholder(__func__); }
- (void)setAction:(nullable SEL)selector { AppKitPlaceholder(__func__); }
- (void)setTarget:(nullable id)target { AppKitPlaceholder(__func__); }
- (void)attachColorList:(nonnull NSColorList *)colorList { AppKitPlaceholder(__func__); }
- (void)detachColorList:(nonnull NSColorList *)colorList { AppKitPlaceholder(__func__); }
@end

@implementation NSColorPicker
- (nullable instancetype)initWithPickerMask:(NSUInteger)mask colorPanel:(nonnull NSColorPanel *)owningColorPanel { AppKitPlaceholder(__func__); }
- (void)insertNewButtonImage:(nonnull NSImage *)newButtonImage in:(nonnull NSButtonCell *)buttonCell { AppKitPlaceholder(__func__); }
- (void)viewSizeChanged:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)attachColorList:(nonnull NSColorList *)colorList { AppKitPlaceholder(__func__); }
- (void)detachColorList:(nonnull NSColorList *)colorList { AppKitPlaceholder(__func__); }
- (void)setMode:(NSColorPanelMode)mode { AppKitPlaceholder(__func__); }
- (void)alphaControlAddedOrRemoved:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSColorPickerTouchBarItem
+ (nonnull instancetype)colorPickerWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)textColorPickerWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)strokeColorPickerWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)colorPickerWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier buttonImage:(nonnull NSImage *)image { AppKitPlaceholder(__func__); }
@end

@implementation NSColorWell
+ (nonnull instancetype)colorWellWithStyle:(NSColorWellStyle)style { AppKitPlaceholder(__func__); }
- (void)deactivate { AppKitPlaceholder(__func__); }
- (void)activate:(BOOL)exclusive { AppKitPlaceholder(__func__); }
- (void)drawWellInside:(NSRect)insideRect { AppKitPlaceholder(__func__); }
- (void)takeColorFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSCustomImageRep
- (nonnull instancetype)initWithSize:(NSSize)size flipped:(BOOL)drawingHandlerShouldBeCalledWithFlippedContext drawingHandler:(nonnull BOOL (^)(NSRect))drawingHandler { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDrawSelector:(nonnull SEL)selector delegate:(nonnull id)delegate { AppKitPlaceholder(__func__); }
@end

@implementation NSCustomTouchBarItem
@end

@implementation NSDocumentController
+ (__kindof NSDocumentController *)sharedDocumentController { AppKitPlaceholder(__func__); }
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)documentForURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)documentForWindow:(nonnull NSWindow *)window { AppKitPlaceholder(__func__); }
- (void)addDocument:(nonnull NSDocument *)document { AppKitPlaceholder(__func__); }
- (void)removeDocument:(nonnull NSDocument *)document { AppKitPlaceholder(__func__); }
- (void)newDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)openUntitledDocumentAndDisplay:(BOOL)displayDocument error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)makeUntitledDocumentOfType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)openDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSURL *> *)URLsFromRunningOpenPanel { AppKitPlaceholder(__func__); }
- (NSInteger)runModalOpenPanel:(nonnull NSOpenPanel *)openPanel forTypes:(nullable NSArray<NSString *> *)types { AppKitPlaceholder(__func__); }
- (void)beginOpenPanelWithCompletionHandler:(nonnull void (^)(NSArray<NSURL *> * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)beginOpenPanel:(nonnull NSOpenPanel *)openPanel forTypes:(nullable NSArray<NSString *> *)inTypes completionHandler:(nonnull void (^)(NSInteger))completionHandler { AppKitPlaceholder(__func__); }
- (void)openDocumentWithContentsOfURL:(nonnull NSURL *)url display:(BOOL)displayDocument completionHandler:(nonnull void (^)(NSDocument * _Nullable __strong, BOOL, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)makeDocumentWithContentsOfURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)reopenDocumentForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(nonnull NSURL *)contentsURL display:(BOOL)displayDocument completionHandler:(nonnull void (^)(NSDocument * _Nullable __strong, BOOL, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)makeDocumentForURL:(nullable NSURL *)urlOrNil withContentsOfURL:(nonnull NSURL *)contentsURL ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (void)saveAllDocuments:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)reviewUnsavedDocumentsWithAlertTitle:(nullable NSString *)title cancellable:(BOOL)cancellable delegate:(nullable id)delegate didReviewAllSelector:(nullable SEL)didReviewAllSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)closeAllDocumentsWithDelegate:(nullable id)delegate didCloseAllSelector:(nullable SEL)didCloseAllSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (nullable __kindof NSDocument *)duplicateDocumentWithContentsOfURL:(nonnull NSURL *)url copying:(BOOL)duplicateByCopying displayName:(nullable NSString *)displayNameOrNil error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nonnull NSMenuItem *)standardShareMenuItem { AppKitPlaceholder(__func__); }
- (void)presentError:(nonnull NSError *)error modalForWindow:(nonnull NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)presentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (nonnull NSError *)willPresentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (void)clearRecentDocuments:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)noteNewRecentDocument:(nonnull NSDocument *)document { AppKitPlaceholder(__func__); }
- (void)noteNewRecentDocumentURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (nullable NSString *)typeForContentsOfURL:(nonnull NSURL *)url error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable Class)documentClassForType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (nullable NSString *)displayNameForType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (void)restoreWindowWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier state:(nonnull NSCoder *)state completionHandler:(nonnull void (^)(NSWindow * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSDraggingImageComponent
+ (nonnull NSDraggingImageComponent *)draggingImageComponentWithKey:(nonnull NSDraggingImageComponentKey)key { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithKey:(nonnull NSDraggingImageComponentKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSDraggingItem
- (nonnull instancetype)initWithPasteboardWriter:(nonnull id<NSPasteboardWriting>)pasteboardWriter { AppKitPlaceholder(__func__); }
- (void)setDraggingFrame:(NSRect)frame contents:(nullable id)contents { AppKitPlaceholder(__func__); }
@end

@implementation NSDraggingSession
- (void)enumerateDraggingItemsWithOptions:(NSDraggingItemEnumerationOptions)enumOpts forView:(nullable NSView *)view classes:(nonnull NSArray<Class> *)classArray searchOptions:(nonnull NSDictionary<NSPasteboardReadingOptionKey,id> *)searchOptions usingBlock:(nonnull void (^)(NSDraggingItem * _Nonnull __strong, NSInteger, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
@end

@implementation NSFilePromiseProvider
- (nonnull instancetype)initWithFileType:(nonnull NSString *)fileType delegate:(nonnull id<NSFilePromiseProviderDelegate>)delegate { AppKitPlaceholder(__func__); }
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
@end

@implementation NSFilePromiseReceiver
+ (NSArray<NSString *> *)readableDraggedTypes { AppKitPlaceholder(__func__); }
- (void)receivePromisedFilesAtDestination:(nonnull NSURL *)destinationDir options:(nonnull NSDictionary *)options operationQueue:(nonnull NSOperationQueue *)operationQueue reader:(nonnull void (^)(NSURL * _Nonnull __strong, NSError * _Nullable __strong))reader { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
@end

@implementation NSEPSImageRep
+ (nullable instancetype)imageRepWithData:(nonnull NSData *)epsData { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)epsData { AppKitPlaceholder(__func__); }
- (void)prepareGState { AppKitPlaceholder(__func__); }
@end

@implementation NSGradient
- (nullable instancetype)initWithStartingColor:(nonnull NSColor *)startingColor endingColor:(nonnull NSColor *)endingColor { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithColors:(nonnull NSArray<NSColor *> *)colorArray { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithColorsAndLocations:(nonnull NSColor *)firstColor, ... { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithColors:(nonnull NSArray<NSColor *> *)colorArray atLocations:(nullable const CGFloat *)locations colorSpace:(nonnull NSColorSpace *)colorSpace { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)drawFromPoint:(NSPoint)startingPoint toPoint:(NSPoint)endingPoint options:(NSGradientDrawingOptions)options { AppKitPlaceholder(__func__); }
- (void)drawInRect:(NSRect)rect angle:(CGFloat)angle { AppKitPlaceholder(__func__); }
- (void)drawInBezierPath:(nonnull NSBezierPath *)path angle:(CGFloat)angle { AppKitPlaceholder(__func__); }
- (void)drawFromCenter:(NSPoint)startCenter radius:(CGFloat)startRadius toCenter:(NSPoint)endCenter radius:(CGFloat)endRadius options:(NSGradientDrawingOptions)options { AppKitPlaceholder(__func__); }
- (void)drawInRect:(NSRect)rect relativeCenterPosition:(NSPoint)relativeCenterPosition { AppKitPlaceholder(__func__); }
- (void)drawInBezierPath:(nonnull NSBezierPath *)path relativeCenterPosition:(NSPoint)relativeCenterPosition { AppKitPlaceholder(__func__); }
- (void)getColor:(NSColor * _Nonnull __autoreleasing * _Nullable)color location:(nullable CGFloat *)location atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nonnull NSColor *)interpolatedColorAtLocation:(CGFloat)location { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSGroupTouchBarItem
+ (nonnull instancetype)groupItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier items:(nonnull NSArray<NSTouchBarItem *> *)items { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)groupItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier items:(nonnull NSArray<NSTouchBarItem *> *)items allowedCompressionOptions:(nonnull NSUserInterfaceCompressionOptions *)allowedCompressionOptions { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)alertStyleGroupItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier { AppKitPlaceholder(__func__); }
@end

@implementation NSGestureRecognizer
- (nonnull instancetype)initWithTarget:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSPoint)locationInView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSClickGestureRecognizer
@end

@implementation NSPanGestureRecognizer
- (NSPoint)translationInView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (void)setTranslation:(NSPoint)translation inView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (NSPoint)velocityInView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
@end

@implementation NSPressGestureRecognizer
@end

@implementation NSMagnificationGestureRecognizer
@end

@implementation NSRotationGestureRecognizer
@end

@implementation NSLayoutAnchor
- (nonnull NSLayoutConstraint *)constraintEqualToAnchor:(nonnull NSLayoutAnchor<id> *)anchor { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(nonnull NSLayoutAnchor<id> *)anchor { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(nonnull NSLayoutAnchor<id> *)anchor { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintEqualToAnchor:(nonnull NSLayoutAnchor<id> *)anchor constant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(nonnull NSLayoutAnchor<id> *)anchor constant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(nonnull NSLayoutAnchor<id> *)anchor constant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutXAxisAnchor
- (nonnull NSLayoutDimension *)anchorWithOffsetToAnchor:(nonnull NSLayoutXAxisAnchor *)otherAnchor { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintEqualToSystemSpacingAfterAnchor:(nonnull NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingAfterAnchor:(nonnull NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingAfterAnchor:(nonnull NSLayoutXAxisAnchor *)anchor multiplier:(CGFloat)multiplier { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutYAxisAnchor
- (nonnull NSLayoutDimension *)anchorWithOffsetToAnchor:(nonnull NSLayoutYAxisAnchor *)otherAnchor { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintEqualToSystemSpacingBelowAnchor:(nonnull NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToSystemSpacingBelowAnchor:(nonnull NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToSystemSpacingBelowAnchor:(nonnull NSLayoutYAxisAnchor *)anchor multiplier:(CGFloat)multiplier { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutDimension
- (nonnull NSLayoutConstraint *)constraintEqualToConstant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToConstant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToConstant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintEqualToAnchor:(nonnull NSLayoutDimension *)anchor multiplier:(CGFloat)m { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(nonnull NSLayoutDimension *)anchor multiplier:(CGFloat)m { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(nonnull NSLayoutDimension *)anchor multiplier:(CGFloat)m { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintEqualToAnchor:(nonnull NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintGreaterThanOrEqualToAnchor:(nonnull NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutConstraint *)constraintLessThanOrEqualToAnchor:(nonnull NSLayoutDimension *)anchor multiplier:(CGFloat)m constant:(CGFloat)c { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutConstraint
+ (nonnull NSArray<NSLayoutConstraint *> *)constraintsWithVisualFormat:(nonnull NSString *)format options:(NSLayoutFormatOptions)opts metrics:(nullable NSDictionary<NSString *,id> *)metrics views:(nonnull NSDictionary<NSString *,id> *)views { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)constraintWithItem:(nonnull id)view1 attribute:(NSLayoutAttribute)attr1 relatedBy:(NSLayoutRelation)relation toItem:(nullable id)view2 attribute:(NSLayoutAttribute)attr2 multiplier:(CGFloat)multiplier constant:(CGFloat)c { AppKitPlaceholder(__func__); }
+ (void)activateConstraints:(nonnull NSArray<NSLayoutConstraint *> *)constraints { AppKitPlaceholder(__func__); }
+ (void)deactivateConstraints:(nonnull NSArray<NSLayoutConstraint *> *)constraints { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutGuide
- (nonnull NSArray<NSLayoutConstraint *> *)constraintsAffectingLayoutForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSImageSymbolConfiguration
+ (nonnull instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(NSFontWeight)weight scale:(NSImageSymbolScale)scale { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithPointSize:(CGFloat)pointSize weight:(NSFontWeight)weight { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithTextStyle:(nonnull NSFontTextStyle)style scale:(NSImageSymbolScale)scale { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithTextStyle:(nonnull NSFontTextStyle)style { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithScale:(NSImageSymbolScale)scale { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationPreferringMonochrome __attribute__((swift_name("preferringMonochrome()"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationPreferringHierarchical __attribute__((swift_name("preferringHierarchical()"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithHierarchicalColor:(nonnull NSColor *)hierarchicalColor { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithPaletteColors:(nonnull NSArray<NSColor *> *)paletteColors { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationPreferringMulticolor __attribute__((swift_name("preferringMulticolor()"))) { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithVariableValueMode:(NSImageSymbolVariableValueMode)variableValueMode { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)configurationWithColorRenderingMode:(NSImageSymbolColorRenderingMode)mode { AppKitPlaceholder(__func__); }
- (nonnull instancetype)configurationByApplyingConfiguration:(nonnull NSImageSymbolConfiguration *)configuration { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSImageCell
@end

@implementation NSImageView
+ (nonnull instancetype)imageViewWithImage:(nonnull NSImage *)image { AppKitPlaceholder(__func__); }
+ (NSImageDynamicRange)defaultPreferredImageDynamicRange { AppKitPlaceholder(__func__); }
+ (void)setDefaultPreferredImageDynamicRange:(NSImageDynamicRange)value { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubberSelectionStyle
+ (NSScrubberSelectionStyle *)outlineOverlayStyle { AppKitPlaceholder(__func__); }
+ (NSScrubberSelectionStyle *)roundedBackgroundStyle { AppKitPlaceholder(__func__); }
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable __kindof NSScrubberSelectionView *)makeSelectionView { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubber
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)reloadData { AppKitPlaceholder(__func__); }
- (void)performSequentialBatchUpdates:(nonnull void (^)(void))updateBlock { AppKitPlaceholder(__func__); }
- (void)insertItemsAtIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (void)removeItemsAtIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (void)reloadItemsAtIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (void)moveItemAtIndex:(NSInteger)oldIndex toIndex:(NSInteger)newIndex { AppKitPlaceholder(__func__); }
- (void)scrollItemAtIndex:(NSInteger)index toAlignment:(NSScrubberAlignment)alignment { AppKitPlaceholder(__func__); }
- (nullable __kindof NSScrubberItemView *)itemViewForItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)registerClass:(nullable Class)itemViewClass forItemIdentifier:(nonnull NSUserInterfaceItemIdentifier)itemIdentifier { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forItemIdentifier:(nonnull NSUserInterfaceItemIdentifier)itemIdentifier { AppKitPlaceholder(__func__); }
- (nullable __kindof NSScrubberItemView *)makeItemWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)itemIdentifier owner:(nullable id)owner { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubberArrangedView
- (void)applyLayoutAttributes:(nonnull __kindof NSScrubberLayoutAttributes *)layoutAttributes { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubberSelectionView
@end

@implementation NSScrubberItemView
@end

@implementation NSScrubberTextItemView
@end

@implementation NSScrubberImageItemView
@end

@implementation NSScrubberLayoutAttributes
+ (nonnull instancetype)layoutAttributesForItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubberLayout
+ (Class)layoutAttributesClass { AppKitPlaceholder(__func__); }
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)invalidateLayout { AppKitPlaceholder(__func__); }
- (void)prepareLayout { AppKitPlaceholder(__func__); }
- (nullable __kindof NSScrubberLayoutAttributes *)layoutAttributesForItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nonnull NSSet<__kindof NSScrubberLayoutAttributes *> *)layoutAttributesForItemsInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (BOOL)shouldInvalidateLayoutForChangeFromVisibleRect:(NSRect)fromVisibleRect toVisibleRect:(NSRect)toVisibleRect { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubberFlowLayout
- (void)invalidateLayoutForItemsAtIndexes:(nonnull NSIndexSet *)invalidItemIndexes { AppKitPlaceholder(__func__); }
@end

@implementation NSScrubberProportionalLayout
- (nonnull instancetype)initWithNumberOfVisibleItems:(NSInteger)numberOfVisibleItems { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSSharingService
+ (nonnull NSArray<NSSharingService *> *)sharingServicesForItems:(nonnull NSArray *)items { AppKitPlaceholder(__func__); }
+ (nullable NSSharingService *)sharingServiceNamed:(nonnull NSSharingServiceName)serviceName { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title image:(nonnull NSImage *)image alternateImage:(nullable NSImage *)alternateImage handler:(nonnull void (^)(void))block { AppKitPlaceholder(__func__); }
- (BOOL)canPerformWithItems:(nullable NSArray *)items { AppKitPlaceholder(__func__); }
- (void)performWithItems:(nonnull NSArray *)items { AppKitPlaceholder(__func__); }
@end

@implementation NSSharingServicePicker
- (nonnull instancetype)initWithItems:(nonnull NSArray *)items { AppKitPlaceholder(__func__); }
- (void)showRelativeToRect:(NSRect)rect ofView:(nonnull NSView *)view preferredEdge:(NSRectEdge)preferredEdge { AppKitPlaceholder(__func__); }
- (void)close { AppKitPlaceholder(__func__); }
@end

@implementation NSSharingServicePickerTouchBarItem
@end

@implementation NSSliderAccessory
+ (nonnull NSSliderAccessory *)accessoryWithImage:(nonnull NSImage *)image { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSSliderAccessoryBehavior
+ (NSSliderAccessoryBehavior *)automaticBehavior { AppKitPlaceholder(__func__); }
+ (NSSliderAccessoryBehavior *)valueStepBehavior { AppKitPlaceholder(__func__); }
+ (NSSliderAccessoryBehavior *)valueResetBehavior { AppKitPlaceholder(__func__); }
+ (nonnull NSSliderAccessoryBehavior *)behaviorWithTarget:(nullable id)target action:(nonnull SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull NSSliderAccessoryBehavior *)behaviorWithHandler:(nonnull void (^)(NSSliderAccessory * _Nonnull __strong))handler { AppKitPlaceholder(__func__); }
- (void)handleAction:(nonnull NSSliderAccessory *)sender { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSSliderTouchBarItem
@end

@implementation NSSpeechRecognizer
- (nullable instancetype)init { AppKitPlaceholder(__func__); }
- (void)startListening { AppKitPlaceholder(__func__); }
- (void)stopListening { AppKitPlaceholder(__func__); }
@end

@implementation NSSpeechSynthesizer
- (nullable instancetype)initWithVoice:(nullable NSSpeechSynthesizerVoiceName)voice { AppKitPlaceholder(__func__); }
- (BOOL)startSpeakingString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (BOOL)startSpeakingString:(nonnull NSString *)string toURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (void)stopSpeaking { AppKitPlaceholder(__func__); }
- (void)stopSpeakingAtBoundary:(NSSpeechBoundary)boundary { AppKitPlaceholder(__func__); }
- (void)pauseSpeakingAtBoundary:(NSSpeechBoundary)boundary { AppKitPlaceholder(__func__); }
- (void)continueSpeaking { AppKitPlaceholder(__func__); }
- (nullable NSSpeechSynthesizerVoiceName)voice { AppKitPlaceholder(__func__); }
- (BOOL)setVoice:(nullable NSSpeechSynthesizerVoiceName)voice { AppKitPlaceholder(__func__); }
- (void)addSpeechDictionary:(nonnull NSDictionary<NSSpeechDictionaryKey,id> *)speechDictionary { AppKitPlaceholder(__func__); }
- (nonnull NSString *)phonemesFromText:(nonnull NSString *)text { AppKitPlaceholder(__func__); }
- (nullable id)objectForProperty:(nonnull NSSpeechPropertyKey)property error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)setObject:(nullable id)object forProperty:(nonnull NSSpeechPropertyKey)property error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
+ (BOOL)isAnyApplicationSpeaking { AppKitPlaceholder(__func__); }
+ (NSSpeechSynthesizerVoiceName)defaultVoice { AppKitPlaceholder(__func__); }
+ (NSArray<NSSpeechSynthesizerVoiceName> *)availableVoices { AppKitPlaceholder(__func__); }
+ (nonnull NSDictionary<NSVoiceAttributeKey,id> *)attributesForVoice:(nonnull NSSpeechSynthesizerVoiceName)voice { AppKitPlaceholder(__func__); }
@end

@implementation NSSpellChecker
+ (NSSpellChecker *)sharedSpellChecker { AppKitPlaceholder(__func__); }
+ (BOOL)sharedSpellCheckerExists { AppKitPlaceholder(__func__); }
+ (NSInteger)uniqueSpellDocumentTag { AppKitPlaceholder(__func__); }
- (NSRange)checkSpellingOfString:(nonnull NSString *)stringToCheck startingAt:(NSInteger)startingOffset language:(nullable NSString *)language wrap:(BOOL)wrapFlag inSpellDocumentWithTag:(NSInteger)tag wordCount:(nullable NSInteger *)wordCount { AppKitPlaceholder(__func__); }
- (NSRange)checkSpellingOfString:(nonnull NSString *)stringToCheck startingAt:(NSInteger)startingOffset { AppKitPlaceholder(__func__); }
- (NSInteger)countWordsInString:(nonnull NSString *)stringToCount language:(nullable NSString *)language { AppKitPlaceholder(__func__); }
- (NSRange)checkGrammarOfString:(nonnull NSString *)stringToCheck startingAt:(NSInteger)startingOffset language:(nullable NSString *)language wrap:(BOOL)wrapFlag inSpellDocumentWithTag:(NSInteger)tag details:(NSArray<NSDictionary<NSString *,id> *> * _Nullable __autoreleasing * _Nullable)details { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSTextCheckingResult *> *)checkString:(nonnull NSString *)stringToCheck range:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nullable NSDictionary<NSTextCheckingOptionKey,id> *)options inSpellDocumentWithTag:(NSInteger)tag orthography:(NSOrthography * _Nullable __autoreleasing * _Nullable)orthography wordCount:(nullable NSInteger *)wordCount { AppKitPlaceholder(__func__); }
- (NSInteger)requestCheckingOfString:(nonnull NSString *)stringToCheck range:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nullable NSDictionary<NSTextCheckingOptionKey,id> *)options inSpellDocumentWithTag:(NSInteger)tag completionHandler:(void (^ _Nullable __strong)(NSInteger, NSArray<NSTextCheckingResult *> * _Nonnull __strong, NSOrthography * _Nonnull __strong, NSInteger))completionHandler { AppKitPlaceholder(__func__); }
- (NSInteger)requestCandidatesForSelectedRange:(NSRange)selectedRange inString:(nonnull NSString *)stringToCheck types:(NSTextCheckingTypes)checkingTypes options:(nullable NSDictionary<NSTextCheckingOptionKey,id> *)options inSpellDocumentWithTag:(NSInteger)tag completionHandler:(void (^ _Nullable __strong)(NSInteger, NSArray<NSTextCheckingResult *> * _Nonnull __strong))completionHandler { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)menuForResult:(nonnull NSTextCheckingResult *)result string:(nonnull NSString *)checkedString options:(nullable NSDictionary<NSTextCheckingOptionKey,id> *)options atLocation:(NSPoint)location inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSString *> *)userQuotesArrayForLanguage:(nonnull NSString *)language { AppKitPlaceholder(__func__); }
- (void)updateSpellingPanelWithMisspelledWord:(nonnull NSString *)word { AppKitPlaceholder(__func__); }
- (void)updateSpellingPanelWithGrammarString:(nonnull NSString *)string detail:(nonnull NSDictionary<NSString *,id> *)detail { AppKitPlaceholder(__func__); }
- (void)updatePanels { AppKitPlaceholder(__func__); }
- (void)ignoreWord:(nonnull NSString *)wordToIgnore inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSString *> *)ignoredWordsInSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)setIgnoredWords:(nonnull NSArray<NSString *> *)words inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)ignoreGrammarRange:(NSRange)grammarRange inSentence:(nonnull NSString *)sentence inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSString *> *)guessesForWordRange:(NSRange)range inString:(nonnull NSString *)string language:(nullable NSString *)language inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (nullable NSString *)correctionForWordRange:(NSRange)range inString:(nonnull NSString *)string language:(nonnull NSString *)language inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSString *> *)completionsForPartialWordRange:(NSRange)range inString:(nonnull NSString *)string language:(nullable NSString *)language inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (nullable NSString *)languageForWordRange:(NSRange)range inString:(nonnull NSString *)string orthography:(nullable NSOrthography *)orthography { AppKitPlaceholder(__func__); }
- (void)closeSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)recordResponse:(NSCorrectionResponse)response toCorrection:(nonnull NSString *)correction forWord:(nonnull NSString *)word language:(nullable NSString *)language inSpellDocumentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)showCorrectionIndicatorOfType:(NSCorrectionIndicatorType)type primaryString:(nonnull NSString *)primaryString alternativeStrings:(nonnull NSArray<NSString *> *)alternativeStrings forStringInRect:(NSRect)rectOfTypedString view:(nonnull NSView *)view completionHandler:(void (^ _Nullable __strong)(NSString * _Null_unspecified __strong))completionBlock { AppKitPlaceholder(__func__); }
- (void)dismissCorrectionIndicatorForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)showInlinePredictionForCandidates:(nonnull NSArray<NSTextCheckingResult *> *)candidates client:(nonnull id<NSTextInputClient>)client { AppKitPlaceholder(__func__); }
- (BOOL)preventsAutocorrectionBeforeString:(nonnull NSString *)string language:(nullable NSString *)language { AppKitPlaceholder(__func__); }
- (BOOL)deletesAutospaceBetweenString:(nonnull NSString *)precedingString andString:(nonnull NSString *)followingString language:(nullable NSString *)language { AppKitPlaceholder(__func__); }
- (void)setWordFieldStringValue:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (void)learnWord:(nonnull NSString *)word { AppKitPlaceholder(__func__); }
- (BOOL)hasLearnedWord:(nonnull NSString *)word { AppKitPlaceholder(__func__); }
- (void)unlearnWord:(nonnull NSString *)word { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticTextReplacementEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticSpellingCorrectionEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticQuoteSubstitutionEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticDashSubstitutionEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticCapitalizationEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticPeriodSubstitutionEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticTextCompletionEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isAutomaticInlinePredictionEnabled { AppKitPlaceholder(__func__); }
- (nonnull NSString *)language { AppKitPlaceholder(__func__); }
- (BOOL)setLanguage:(nonnull NSString *)language { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitView
- (void)drawDividerInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)adjustSubviews { AppKitPlaceholder(__func__); }
- (BOOL)isSubviewCollapsed:(nonnull NSView *)subview { AppKitPlaceholder(__func__); }
- (CGFloat)minPossiblePositionOfDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
- (CGFloat)maxPossiblePositionOfDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
- (void)setPosition:(CGFloat)position ofDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
- (NSLayoutPriority)holdingPriorityForSubviewAtIndex:(NSInteger)subviewIndex { AppKitPlaceholder(__func__); }
- (void)setHoldingPriority:(NSLayoutPriority)priority forSubviewAtIndex:(NSInteger)subviewIndex { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitViewItem
+ (nonnull instancetype)splitViewItemWithViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)sidebarWithViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)contentListWithViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)inspectorWithViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (void)addTopAlignedAccessoryViewController:(nonnull NSSplitViewItemAccessoryViewController *)childViewController { AppKitPlaceholder(__func__); }
- (void)insertTopAlignedAccessoryViewController:(nonnull NSSplitViewItemAccessoryViewController *)childViewController atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeTopAlignedAccessoryViewControllerAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)addBottomAlignedAccessoryViewController:(nonnull NSSplitViewItemAccessoryViewController *)childViewController { AppKitPlaceholder(__func__); }
- (void)insertBottomAlignedAccessoryViewController:(nonnull NSSplitViewItemAccessoryViewController *)childViewController atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeBottomAlignedAccessoryViewControllerAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitViewController
- (void)addSplitViewItem:(nonnull NSSplitViewItem *)splitViewItem { AppKitPlaceholder(__func__); }
- (void)insertSplitViewItem:(nonnull NSSplitViewItem *)splitViewItem atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeSplitViewItem:(nonnull NSSplitViewItem *)splitViewItem { AppKitPlaceholder(__func__); }
- (nullable NSSplitViewItem *)splitViewItemForViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
- (void)viewDidLoad { AppKitPlaceholder(__func__); }
- (BOOL)splitView:(nonnull NSSplitView *)splitView canCollapseSubview:(nonnull NSView *)subview { AppKitPlaceholder(__func__); }
- (BOOL)splitView:(nonnull NSSplitView *)splitView shouldCollapseSubview:(nonnull NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
- (BOOL)splitView:(nonnull NSSplitView *)splitView shouldHideDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
- (NSRect)splitView:(nonnull NSSplitView *)splitView effectiveRect:(NSRect)proposedEffectiveRect forDrawnRect:(NSRect)drawnRect ofDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
- (NSRect)splitView:(nonnull NSSplitView *)splitView additionalEffectiveRectOfDividerAtIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
@end

@implementation NSScrollEdgeEffectStyle
+ (NSScrollEdgeEffectStyle *)automaticStyle { AppKitPlaceholder(__func__); }
+ (NSScrollEdgeEffectStyle *)softStyle { AppKitPlaceholder(__func__); }
+ (NSScrollEdgeEffectStyle *)hardStyle { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitViewItemAccessoryViewController
- (void)viewWillAppear { AppKitPlaceholder(__func__); }
- (void)viewDidAppear { AppKitPlaceholder(__func__); }
- (void)viewWillDisappear { AppKitPlaceholder(__func__); }
- (void)viewDidDisappear { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSSavePanel
+ (nonnull NSSavePanel *)savePanel { AppKitPlaceholder(__func__); }
@dynamic delegate;
@dynamic title;
- (void)validateVisibleColumns { AppKitPlaceholder(__func__); }
- (void)ok:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)cancel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)beginSheetModalForWindow:(nonnull NSWindow *)window completionHandler:(nonnull void (^)(NSModalResponse))handler { AppKitPlaceholder(__func__); }
- (void)beginWithCompletionHandler:(nonnull void (^)(NSModalResponse))handler { AppKitPlaceholder(__func__); }
- (NSModalResponse)runModal { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenPanel
+ (nonnull NSOpenPanel *)openPanel { AppKitPlaceholder(__func__); }
@end

@implementation NSPageLayout
+ (nonnull NSPageLayout *)pageLayout { AppKitPlaceholder(__func__); }
- (void)addAccessoryController:(nonnull NSViewController *)accessoryController { AppKitPlaceholder(__func__); }
- (void)removeAccessoryController:(nonnull NSViewController *)accessoryController { AppKitPlaceholder(__func__); }
- (void)beginSheetUsingPrintInfo:(nonnull NSPrintInfo *)printInfo onWindow:(nonnull NSWindow *)parentWindow completionHandler:(void (^ _Nullable __strong)(NSPageLayoutResult))handler { AppKitPlaceholder(__func__); }
- (void)beginSheetWithPrintInfo:(nonnull NSPrintInfo *)printInfo modalForWindow:(nonnull NSWindow *)docWindow delegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (NSInteger)runModalWithPrintInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
- (NSInteger)runModal { AppKitPlaceholder(__func__); }
@end

@implementation NSPasteboardItem
- (nullable NSPasteboardType)availableTypeFromArray:(nonnull NSArray<NSPasteboardType> *)types { AppKitPlaceholder(__func__); }
- (BOOL)setDataProvider:(nonnull id<NSPasteboardItemDataProvider>)dataProvider forTypes:(nonnull NSArray<NSPasteboardType> *)types { AppKitPlaceholder(__func__); }
- (BOOL)setData:(nonnull NSData *)data forType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (BOOL)setString:(nonnull NSString *)string forType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (BOOL)setPropertyList:(nonnull id)propertyList forType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (nullable NSData *)dataForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (nullable NSString *)stringForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (nullable id)propertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (void)detectPatternsForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSSet<NSPasteboardDetectionPattern> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectValuesForPatterns:(nonnull NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardDetectionPattern,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)detectMetadataForTypes:(nonnull NSSet<NSPasteboardMetadataType> *)types completionHandler:(nonnull void (^)(NSDictionary<NSPasteboardMetadataType,id> * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
@end

@implementation NSPopoverTouchBarItem
- (void)showPopover:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)dismissPopover:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nonnull NSGestureRecognizer *)makeStandardActivatePopoverGestureRecognizer { AppKitPlaceholder(__func__); }
@end

@implementation NSMenuItemCell
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)calcSize { AppKitPlaceholder(__func__); }
- (NSRect)stateImageRectForBounds:(NSRect)cellFrame { AppKitPlaceholder(__func__); }
- (NSRect)titleRectForBounds:(NSRect)cellFrame { AppKitPlaceholder(__func__); }
- (NSRect)keyEquivalentRectForBounds:(NSRect)cellFrame { AppKitPlaceholder(__func__); }
- (void)drawSeparatorItemWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawStateImageWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawImageWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawTitleWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawKeyEquivalentWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawBorderAndBackgroundWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
@dynamic tag;
@end

@implementation NSPopUpButtonCell
- (nonnull instancetype)initTextCell:(nonnull NSString *)stringValue pullsDown:(BOOL)pullDown { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)addItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)addItemsWithTitles:(nonnull NSArray<NSString *> *)itemTitles { AppKitPlaceholder(__func__); }
- (void)insertItemWithTitle:(nonnull NSString *)title atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)removeItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeAllItems { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItem:(nonnull NSMenuItem *)item { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithRepresentedObject:(nullable id)obj { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithTarget:(nullable id)target andAction:(nullable SEL)actionSelector { AppKitPlaceholder(__func__); }
- (nullable NSMenuItem *)itemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nullable NSMenuItem *)itemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)selectItem:(nullable NSMenuItem *)item { AppKitPlaceholder(__func__); }
- (void)selectItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)selectItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (BOOL)selectItemWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)synchronizeTitleAndSelectedItem { AppKitPlaceholder(__func__); }
- (nonnull NSString *)itemTitleAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)attachPopUpWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)dismissPopUp { AppKitPlaceholder(__func__); }
- (void)performClickWithFrame:(NSRect)frame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
@end

@implementation NSPopUpButton
+ (nonnull instancetype)popUpButtonWithMenu:(nonnull NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)pullDownButtonWithTitle:(nonnull NSString *)title menu:(nonnull NSMenu *)menu { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)pullDownButtonWithImage:(nonnull NSImage *)image menu:(nonnull NSMenu *)menu { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)pullDownButtonWithTitle:(nonnull NSString *)title image:(nonnull NSImage *)image menu:(nonnull NSMenu *)menu { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithFrame:(NSRect)buttonFrame pullsDown:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)addItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)addItemsWithTitles:(nonnull NSArray<NSString *> *)itemTitles { AppKitPlaceholder(__func__); }
- (void)insertItemWithTitle:(nonnull NSString *)title atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)removeItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeAllItems { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItem:(nonnull NSMenuItem *)item { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithRepresentedObject:(nullable id)obj { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithTarget:(nullable id)target andAction:(nullable SEL)actionSelector { AppKitPlaceholder(__func__); }
- (nullable NSMenuItem *)itemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nullable NSMenuItem *)itemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (void)selectItem:(nullable NSMenuItem *)item { AppKitPlaceholder(__func__); }
- (void)selectItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)selectItemWithTitle:(nonnull NSString *)title { AppKitPlaceholder(__func__); }
- (BOOL)selectItemWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
@dynamic selectedTag;
- (void)synchronizeTitleAndSelectedItem { AppKitPlaceholder(__func__); }
- (nonnull NSString *)itemTitleAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintOperation
+ (nonnull NSPrintOperation *)printOperationWithView:(nonnull NSView *)view printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)PDFOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toData:(nonnull NSMutableData *)data printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)PDFOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toPath:(nonnull NSString *)path printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)EPSOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toData:(nonnull NSMutableData *)data printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)EPSOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toPath:(nonnull NSString *)path printInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)printOperationWithView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)PDFOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toData:(nonnull NSMutableData *)data { AppKitPlaceholder(__func__); }
+ (nonnull NSPrintOperation *)EPSOperationWithView:(nonnull NSView *)view insideRect:(NSRect)rect toData:(nullable NSMutableData *)data { AppKitPlaceholder(__func__); }
+ (NSPrintOperation *)currentOperation { AppKitPlaceholder(__func__); }
+ (void)setCurrentOperation:(NSPrintOperation *)value { AppKitPlaceholder(__func__); }
- (void)runOperationModalForWindow:(nonnull NSWindow *)docWindow delegate:(nullable id)delegate didRunSelector:(nullable SEL)didRunSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)runOperation { AppKitPlaceholder(__func__); }
- (nullable NSGraphicsContext *)createContext { AppKitPlaceholder(__func__); }
- (void)destroyContext { AppKitPlaceholder(__func__); }
- (BOOL)deliverResult { AppKitPlaceholder(__func__); }
- (void)cleanUpOperation { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintPanel
+ (nonnull NSPrintPanel *)printPanel { AppKitPlaceholder(__func__); }
- (void)addAccessoryController:(nonnull NSViewController<NSPrintPanelAccessorizing> *)accessoryController { AppKitPlaceholder(__func__); }
- (void)removeAccessoryController:(nonnull NSViewController<NSPrintPanelAccessorizing> *)accessoryController { AppKitPlaceholder(__func__); }
- (void)setDefaultButtonTitle:(nullable NSString *)defaultButtonTitle { AppKitPlaceholder(__func__); }
- (nullable NSString *)defaultButtonTitle { AppKitPlaceholder(__func__); }
- (void)beginSheetUsingPrintInfo:(nonnull NSPrintInfo *)printInfo onWindow:(nonnull NSWindow *)parentWindow completionHandler:(void (^ _Nullable __strong)(NSPrintPanelResult))handler { AppKitPlaceholder(__func__); }
- (void)beginSheetWithPrintInfo:(nonnull NSPrintInfo *)printInfo modalForWindow:(nonnull NSWindow *)docWindow delegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (NSInteger)runModalWithPrintInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
- (NSInteger)runModal { AppKitPlaceholder(__func__); }
@end

@implementation NSPDFInfo
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPDFPanel
+ (nonnull NSPDFPanel *)panel { AppKitPlaceholder(__func__); }
- (void)beginSheetWithPDFInfo:(nonnull NSPDFInfo *)pdfInfo modalForWindow:(nullable NSWindow *)docWindow completionHandler:(nonnull void (^)(NSInteger))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSRefreshController
- (void)beginRefreshing { AppKitPlaceholder(__func__); }
- (void)endRefreshing { AppKitPlaceholder(__func__); }
@end

@implementation NSMediaLibraryBrowserController
+ (NSMediaLibraryBrowserController *)sharedMediaLibraryBrowserController { AppKitPlaceholder(__func__); }
- (void)togglePanel:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSScroller
+ (BOOL)isCompatibleWithOverlayScrollers { AppKitPlaceholder(__func__); }
+ (CGFloat)scrollerWidthForControlSize:(NSControlSize)controlSize scrollerStyle:(NSScrollerStyle)scrollerStyle { AppKitPlaceholder(__func__); }
+ (NSScrollerStyle)preferredScrollerStyle { AppKitPlaceholder(__func__); }
- (NSRect)rectForPart:(NSScrollerPart)partCode { AppKitPlaceholder(__func__); }
- (void)checkSpaceForParts { AppKitPlaceholder(__func__); }
@dynamic controlSize;
- (void)drawKnob { AppKitPlaceholder(__func__); }
- (void)drawKnobSlotInRect:(NSRect)slotRect highlight:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSScrollerPart)testPart:(NSPoint)point { AppKitPlaceholder(__func__); }
- (void)trackKnob:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
@end

@implementation NSTextFinder
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)performAction:(NSTextFinderAction)op { AppKitPlaceholder(__func__); }
- (BOOL)validateAction:(NSTextFinderAction)op { AppKitPlaceholder(__func__); }
- (void)cancelFindIndicator { AppKitPlaceholder(__func__); }
+ (void)drawIncrementalMatchHighlightInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)noteClientStringWillChange { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSScrollView
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (NSSize)frameSizeForContentSize:(NSSize)cSize horizontalScrollerClass:(nullable Class)horizontalScrollerClass verticalScrollerClass:(nullable Class)verticalScrollerClass borderType:(NSBorderType)type controlSize:(NSControlSize)controlSize scrollerStyle:(NSScrollerStyle)scrollerStyle { AppKitPlaceholder(__func__); }
+ (NSSize)contentSizeForFrameSize:(NSSize)fSize horizontalScrollerClass:(nullable Class)horizontalScrollerClass verticalScrollerClass:(nullable Class)verticalScrollerClass borderType:(NSBorderType)type controlSize:(NSControlSize)controlSize scrollerStyle:(NSScrollerStyle)scrollerStyle { AppKitPlaceholder(__func__); }
+ (NSSize)frameSizeForContentSize:(NSSize)cSize hasHorizontalScroller:(BOOL)hFlag hasVerticalScroller:(BOOL)vFlag borderType:(NSBorderType)type { AppKitPlaceholder(__func__); }
+ (NSSize)contentSizeForFrameSize:(NSSize)fSize hasHorizontalScroller:(BOOL)hFlag hasVerticalScroller:(BOOL)vFlag borderType:(NSBorderType)type { AppKitPlaceholder(__func__); }
- (void)tile { AppKitPlaceholder(__func__); }
- (void)reflectScrolledClipView:(nonnull NSClipView *)cView { AppKitPlaceholder(__func__); }
- (void)flashScrollers { AppKitPlaceholder(__func__); }
- (void)magnifyToFitRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (void)addFloatingSubview:(nonnull NSView *)view forAxis:(NSEventGestureAxis)axis { AppKitPlaceholder(__func__); }
- (NSView *)findBarView { AppKitPlaceholder(__func__); }
- (void)setFindBarView:(NSView *)value { AppKitPlaceholder(__func__); }
- (BOOL)isFindBarVisible { AppKitPlaceholder(__func__); }
- (void)setFindBarVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)findBarViewDidChangeHeight { AppKitPlaceholder(__func__); }
@end

@implementation NSSegmentedControl
- (BOOL)selectSegmentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)width forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (CGFloat)widthForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setImage:(nullable NSImage *)image forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setImageScaling:(NSImageScaling)scaling forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (NSImageScaling)imageScalingForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setLabel:(nonnull NSString *)label forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSString *)labelForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setMenu:(nullable NSMenu *)menu forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)menuForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setSelected:(BOOL)selected forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (BOOL)isSelectedForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setEnabled:(BOOL)enabled forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (BOOL)isEnabledForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setToolTip:(nullable NSString *)toolTip forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSString *)toolTipForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setTag:(NSInteger)tag forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (NSInteger)tagForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setShowsMenuIndicator:(BOOL)showsMenuIndicator forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (BOOL)showsMenuIndicatorForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setAlignment:(NSTextAlignment)alignment forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (NSTextAlignment)alignmentForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)compressWithPrioritizedCompressionOptions:(nonnull NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions { AppKitPlaceholder(__func__); }
- (NSSize)minimumSizeWithPrioritizedCompressionOptions:(nonnull NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions { AppKitPlaceholder(__func__); }
@end

@implementation NSSegmentedCell
- (BOOL)selectSegmentWithTag:(NSInteger)tag { AppKitPlaceholder(__func__); }
- (void)makeNextSegmentKey { AppKitPlaceholder(__func__); }
- (void)makePreviousSegmentKey { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)width forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (CGFloat)widthForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setImage:(nullable NSImage *)image forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setImageScaling:(NSImageScaling)scaling forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (NSImageScaling)imageScalingForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setLabel:(nonnull NSString *)label forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSString *)labelForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setSelected:(BOOL)selected forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (BOOL)isSelectedForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setEnabled:(BOOL)enabled forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (BOOL)isEnabledForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setMenu:(nullable NSMenu *)menu forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)menuForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setToolTip:(nullable NSString *)toolTip forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (nullable NSString *)toolTipForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)setTag:(NSInteger)tag forSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (NSInteger)tagForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
- (void)drawSegment:(NSInteger)segment inFrame:(NSRect)frame withView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
@end

@implementation NSSharingCollaborationModeRestriction
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(nonnull NSString *)alertTitle alertMessage:(nonnull NSString *)alertMessage { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(nonnull NSString *)alertTitle alertMessage:(nonnull NSString *)alertMessage alertDismissButtonTitle:(nonnull NSString *)alertDismissButtonTitle { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(nonnull NSString *)alertTitle alertMessage:(nonnull NSString *)alertMessage alertDismissButtonTitle:(nonnull NSString *)alertDismissButtonTitle alertRecoverySuggestionButtonTitle:(nonnull NSString *)alertRecoverySuggestionButtonTitle alertRecoverySuggestionButtonLaunchURL:(nonnull NSURL *)alertRecoverySuggestionButtonLaunchURL { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSSliderCell
+ (BOOL)prefersTrackingUntilMouseUp { AppKitPlaceholder(__func__); }
- (NSRect)knobRectFlipped:(BOOL)flipped { AppKitPlaceholder(__func__); }
- (NSRect)barRectFlipped:(BOOL)flipped { AppKitPlaceholder(__func__); }
- (void)drawKnob:(NSRect)knobRect { AppKitPlaceholder(__func__); }
- (void)drawKnob { AppKitPlaceholder(__func__); }
- (void)drawBarInside:(NSRect)rect flipped:(BOOL)flipped { AppKitPlaceholder(__func__); }
@end

@implementation NSSlider
@end

@implementation NSStackView
+ (nonnull instancetype)stackViewWithViews:(nonnull NSArray<NSView *> *)views { AppKitPlaceholder(__func__); }
- (void)setCustomSpacing:(CGFloat)spacing afterView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (CGFloat)customSpacingAfterView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)addArrangedSubview:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)insertArrangedSubview:(nonnull NSView *)view atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeArrangedSubview:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)setVisibilityPriority:(NSStackViewVisibilityPriority)priority forView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (NSStackViewVisibilityPriority)visibilityPriorityForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (NSLayoutPriority)clippingResistancePriorityForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)setClippingResistancePriority:(NSLayoutPriority)clippingResistancePriority forOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (NSLayoutPriority)huggingPriorityForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)setHuggingPriority:(NSLayoutPriority)huggingPriority forOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
@end

@implementation NSSwitch
@end

@implementation NSGridView
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)gridViewWithNumberOfColumns:(NSInteger)columnCount rows:(NSInteger)rowCount { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)gridViewWithViews:(nonnull NSArray<NSArray<NSView *> *> *)rows { AppKitPlaceholder(__func__); }
- (nonnull NSGridRow *)rowAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfRow:(nonnull NSGridRow *)row { AppKitPlaceholder(__func__); }
- (nonnull NSGridColumn *)columnAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfColumn:(nonnull NSGridColumn *)column { AppKitPlaceholder(__func__); }
- (nonnull NSGridCell *)cellAtColumnIndex:(NSInteger)columnIndex rowIndex:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (nullable NSGridCell *)cellForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nonnull NSGridRow *)addRowWithViews:(nonnull NSArray<NSView *> *)views { AppKitPlaceholder(__func__); }
- (nonnull NSGridRow *)insertRowAtIndex:(NSInteger)index withViews:(nonnull NSArray<NSView *> *)views { AppKitPlaceholder(__func__); }
- (void)moveRowAtIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex { AppKitPlaceholder(__func__); }
- (void)removeRowAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nonnull NSGridColumn *)addColumnWithViews:(nonnull NSArray<NSView *> *)views { AppKitPlaceholder(__func__); }
- (nonnull NSGridColumn *)insertColumnAtIndex:(NSInteger)index withViews:(nonnull NSArray<NSView *> *)views { AppKitPlaceholder(__func__); }
- (void)moveColumnAtIndex:(NSInteger)fromIndex toIndex:(NSInteger)toIndex { AppKitPlaceholder(__func__); }
- (void)removeColumnAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)mergeCellsInHorizontalRange:(NSRange)hRange verticalRange:(NSRange)vRange { AppKitPlaceholder(__func__); }
@end

@implementation NSGridRow
- (nonnull NSGridCell *)cellAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)mergeCellsInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSGridColumn
- (nonnull NSGridCell *)cellAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)mergeCellsInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSGridCell
+ (NSView *)emptyContentView { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTextCheckingController
- (nonnull instancetype)initWithClient:(nonnull id<NSTextCheckingClient>)client { AppKitPlaceholder(__func__); }
- (void)invalidate { AppKitPlaceholder(__func__); }
- (void)didChangeTextInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)insertedTextInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)didChangeSelectedRange { AppKitPlaceholder(__func__); }
- (void)considerTextCheckingForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)checkTextInRange:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nonnull NSDictionary<NSTextCheckingOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (void)checkTextInSelection:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)checkTextInDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontSubstitutionsPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)checkSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)showGuessPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)changeSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)ignoreSpelling:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)updateCandidates { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSAttributedStringKey> *)validAnnotations { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)menuAtIndex:(NSUInteger)location clickedOnSelection:(BOOL)clickedOnSelection effectiveRange:(nonnull NSRangePointer)effectiveRange { AppKitPlaceholder(__func__); }
@end

@implementation NSTextInsertionIndicator
@end

@implementation NSTextStorage
- (void)edited:(NSTextStorageEditActions)editedMask range:(NSRange)editedRange changeInLength:(NSInteger)delta { AppKitPlaceholder(__func__); }
- (void)processEditing { AppKitPlaceholder(__func__); }
- (void)invalidateAttributesInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)ensureAttributesAreFixedInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSGlyphGenerator
- (void)generateGlyphsForGlyphStorage:(nonnull id<NSGlyphStorage>)glyphStorage desiredNumberOfCharacters:(NSUInteger)nChars glyphIndex:(nullable NSUInteger *)glyphIndex characterIndex:(nullable NSUInteger *)charIndex { AppKitPlaceholder(__func__); }
+ (NSGlyphGenerator *)sharedGlyphGenerator { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutManager
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)replaceTextStorage:(nonnull NSTextStorage *)newTextStorage { AppKitPlaceholder(__func__); }
- (void)addTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (void)insertTextContainer:(nonnull NSTextContainer *)container atIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (void)removeTextContainerAtIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (void)textContainerChangedGeometry:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (void)textContainerChangedTextView:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (void)invalidateGlyphsForCharacterRange:(NSRange)charRange changeInLength:(NSInteger)delta actualCharacterRange:(nullable NSRangePointer)actualCharRange { AppKitPlaceholder(__func__); }
- (void)invalidateLayoutForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange { AppKitPlaceholder(__func__); }
- (void)invalidateDisplayForCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)invalidateDisplayForGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)processEditingForTextStorage:(nonnull NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange { AppKitPlaceholder(__func__); }
- (void)ensureGlyphsForCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)ensureGlyphsForGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)ensureLayoutForCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)ensureLayoutForGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)ensureLayoutForTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (void)ensureLayoutForBoundingRect:(NSRect)bounds inTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (void)setGlyphs:(nonnull const CGGlyph *)glyphs properties:(nonnull const NSGlyphProperty *)props characterIndexes:(nonnull const NSUInteger *)charIndexes font:(nonnull NSFont *)aFont forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (CGGlyph)CGGlyphAtIndex:(NSUInteger)glyphIndex isValidIndex:(nullable BOOL *)isValidIndex { AppKitPlaceholder(__func__); }
- (CGGlyph)CGGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (BOOL)isValidGlyphIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSGlyphProperty)propertyForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIndexForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)glyphIndexForCharacterAtIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable CGGlyph *)glyphBuffer properties:(nullable NSGlyphProperty *)props characterIndexes:(nullable NSUInteger *)charIndexBuffer bidiLevels:(nullable unsigned char *)bidiLevelBuffer { AppKitPlaceholder(__func__); }
- (void)setTextContainer:(nonnull NSTextContainer *)container forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setLineFragmentRect:(NSRect)fragmentRect forGlyphRange:(NSRange)glyphRange usedRect:(NSRect)usedRect { AppKitPlaceholder(__func__); }
- (void)setExtraLineFragmentRect:(NSRect)fragmentRect usedRect:(NSRect)usedRect textContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (void)setLocation:(NSPoint)location forStartOfGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setNotShownAttribute:(BOOL)flag forGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (void)setDrawsOutsideLineFragment:(BOOL)flag forGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (void)setAttachmentSize:(NSSize)attachmentSize forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)getFirstUnlaidCharacterIndex:(nullable NSUInteger *)charIndex glyphIndex:(nullable NSUInteger *)glyphIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)firstUnlaidCharacterIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)firstUnlaidGlyphIndex { AppKitPlaceholder(__func__); }
- (nullable NSTextContainer *)textContainerForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange { AppKitPlaceholder(__func__); }
- (nullable NSTextContainer *)textContainerForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSRect)usedRectForTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (NSRect)lineFragmentRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange { AppKitPlaceholder(__func__); }
- (NSRect)lineFragmentRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSRect)lineFragmentUsedRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange { AppKitPlaceholder(__func__); }
- (NSRect)lineFragmentUsedRectForGlyphAtIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange withoutAdditionalLayout:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSPoint)locationForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (BOOL)notShownAttributeForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (BOOL)drawsOutsideLineFragmentForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSSize)attachmentSizeForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSRange)truncatedGlyphRangeInLineFragmentForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSRange)glyphRangeForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange { AppKitPlaceholder(__func__); }
- (NSRange)characterRangeForGlyphRange:(NSRange)glyphRange actualGlyphRange:(nullable NSRangePointer)actualGlyphRange { AppKitPlaceholder(__func__); }
- (NSRange)glyphRangeForTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (NSRange)rangeOfNominallySpacedGlyphsContainingIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSRect)boundingRectForGlyphRange:(NSRange)glyphRange inTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (NSRange)glyphRangeForBoundingRect:(NSRect)bounds inTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (NSRange)glyphRangeForBoundingRectWithoutAdditionalLayout:(NSRect)bounds inTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (NSUInteger)glyphIndexForPoint:(NSPoint)point inTextContainer:(nonnull NSTextContainer *)container fractionOfDistanceThroughGlyph:(nullable CGFloat *)partialFraction { AppKitPlaceholder(__func__); }
- (NSUInteger)glyphIndexForPoint:(NSPoint)point inTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(NSPoint)point inTextContainer:(nonnull NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIndexForPoint:(NSPoint)point inTextContainer:(nonnull NSTextContainer *)container fractionOfDistanceBetweenInsertionPoints:(nullable CGFloat *)partialFraction { AppKitPlaceholder(__func__); }
- (NSUInteger)getLineFragmentInsertionPointsForCharacterAtIndex:(NSUInteger)charIndex alternatePositions:(BOOL)aFlag inDisplayOrder:(BOOL)dFlag positions:(nullable CGFloat *)positions characterIndexes:(nullable NSUInteger *)charIndexes { AppKitPlaceholder(__func__); }
- (void)enumerateLineFragmentsForGlyphRange:(NSRange)glyphRange usingBlock:(nonnull void (^)(NSRect, NSRect, NSTextContainer * _Nonnull __strong, NSRange, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (void)enumerateEnclosingRectsForGlyphRange:(NSRange)glyphRange withinSelectedGlyphRange:(NSRange)selectedRange inTextContainer:(nonnull NSTextContainer *)textContainer usingBlock:(nonnull void (^)(NSRect, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (void)drawBackgroundForGlyphRange:(NSRange)glyphsToShow atPoint:(NSPoint)origin { AppKitPlaceholder(__func__); }
- (void)drawGlyphsForGlyphRange:(NSRange)glyphsToShow atPoint:(NSPoint)origin { AppKitPlaceholder(__func__); }
- (void)showCGGlyphs:(nonnull const CGGlyph *)glyphs positions:(nonnull const CGPoint *)positions count:(NSInteger)glyphCount font:(nonnull NSFont *)font textMatrix:(CGAffineTransform)textMatrix attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes inContext:(nonnull CGContextRef)CGContext { AppKitPlaceholder(__func__); }
- (void)fillBackgroundRectArray:(nonnull const NSRect *)rectArray count:(NSUInteger)rectCount forCharacterRange:(NSRange)charRange color:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
- (void)drawUnderlineForGlyphRange:(NSRange)glyphRange underlineType:(NSUnderlineStyle)underlineVal baselineOffset:(CGFloat)baselineOffset lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin { AppKitPlaceholder(__func__); }
- (void)underlineGlyphRange:(NSRange)glyphRange underlineType:(NSUnderlineStyle)underlineVal lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin { AppKitPlaceholder(__func__); }
- (void)drawStrikethroughForGlyphRange:(NSRange)glyphRange strikethroughType:(NSUnderlineStyle)strikethroughVal baselineOffset:(CGFloat)baselineOffset lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin { AppKitPlaceholder(__func__); }
- (void)strikethroughGlyphRange:(NSRange)glyphRange strikethroughType:(NSUnderlineStyle)strikethroughVal lineFragmentRect:(NSRect)lineRect lineFragmentGlyphRange:(NSRange)lineGlyphRange containerOrigin:(NSPoint)containerOrigin { AppKitPlaceholder(__func__); }
- (void)showAttachmentCell:(nonnull NSCell *)cell inRect:(NSRect)rect characterIndex:(NSUInteger)attachmentIndex { AppKitPlaceholder(__func__); }
- (void)setLayoutRect:(NSRect)rect forTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setBoundsRect:(NSRect)rect forTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (NSRect)layoutRectForTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (NSRect)boundsRectForTextBlock:(nonnull NSTextBlock *)block glyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (NSRect)layoutRectForTextBlock:(nonnull NSTextBlock *)block atIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange { AppKitPlaceholder(__func__); }
- (NSRect)boundsRectForTextBlock:(nonnull NSTextBlock *)block atIndex:(NSUInteger)glyphIndex effectiveRange:(nullable NSRangePointer)effectiveGlyphRange { AppKitPlaceholder(__func__); }
- (nonnull NSDictionary<NSAttributedStringKey,id> *)temporaryAttributesAtCharacterIndex:(NSUInteger)charIndex effectiveRange:(nullable NSRangePointer)effectiveCharRange { AppKitPlaceholder(__func__); }
- (void)setTemporaryAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attrs forCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)addTemporaryAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attrs forCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)removeTemporaryAttribute:(nonnull NSAttributedStringKey)attrName forCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (nullable id)temporaryAttribute:(nonnull NSAttributedStringKey)attrName atCharacterIndex:(NSUInteger)location effectiveRange:(nullable NSRangePointer)range { AppKitPlaceholder(__func__); }
- (nullable id)temporaryAttribute:(nonnull NSAttributedStringKey)attrName atCharacterIndex:(NSUInteger)location longestEffectiveRange:(nullable NSRangePointer)range inRange:(NSRange)rangeLimit { AppKitPlaceholder(__func__); }
- (nonnull NSDictionary<NSAttributedStringKey,id> *)temporaryAttributesAtCharacterIndex:(NSUInteger)location longestEffectiveRange:(nullable NSRangePointer)range inRange:(NSRange)rangeLimit { AppKitPlaceholder(__func__); }
- (void)addTemporaryAttribute:(nonnull NSAttributedStringKey)attrName value:(nonnull id)value forCharacterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (CGFloat)defaultLineHeightForFont:(nonnull NSFont *)theFont { AppKitPlaceholder(__func__); }
- (CGFloat)defaultBaselineOffsetForFont:(nonnull NSFont *)theFont { AppKitPlaceholder(__func__); }
- (nonnull NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
- (NSUInteger)layoutOptions { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContainer
- (nonnull instancetype)initWithSize:(CGSize)size { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (CGRect)lineFragmentRectForProposedRect:(CGRect)proposedRect atIndex:(NSUInteger)characterIndex writingDirection:(NSWritingDirection)baseWritingDirection remainingRect:(nullable CGRect *)remainingRect { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (NSTextLayoutOrientation)layoutOrientation { AppKitPlaceholder(__func__); }
@end

@implementation NSTokenFieldCell
+ (NSTimeInterval)defaultCompletionDelay { AppKitPlaceholder(__func__); }
+ (NSCharacterSet *)defaultTokenizingCharacterSet { AppKitPlaceholder(__func__); }
@end

@implementation NSTokenField
@dynamic delegate;
+ (NSTimeInterval)defaultCompletionDelay { AppKitPlaceholder(__func__); }
+ (NSCharacterSet *)defaultTokenizingCharacterSet { AppKitPlaceholder(__func__); }
@end

@implementation NSToolbar
- (nonnull instancetype)initWithIdentifier:(nonnull NSToolbarIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (void)insertItemWithItemIdentifier:(nonnull NSToolbarItemIdentifier)itemIdentifier atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeItemWithItemIdentifier:(nonnull NSToolbarItemIdentifier)itemIdentifier __attribute__((swift_name("removeItem(identifier:)"))) { AppKitPlaceholder(__func__); }
- (void)runCustomizationPalette:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)validateVisibleItems { AppKitPlaceholder(__func__); }
@end

@implementation NSToolbarItem
- (nonnull instancetype)initWithItemIdentifier:(nonnull NSToolbarItemIdentifier)itemIdentifier { AppKitPlaceholder(__func__); }
- (void)validate { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSTrackingSeparatorToolbarItem
+ (nonnull instancetype)trackingSeparatorToolbarItemWithIdentifier:(nonnull NSToolbarItemIdentifier)identifier splitView:(nonnull NSSplitView *)splitView dividerIndex:(NSInteger)dividerIndex { AppKitPlaceholder(__func__); }
@end

@implementation NSViewCornerRadius
+ (nonnull NSViewCornerRadius *)fixedRadius:(CGFloat)radius __attribute__((swift_name("fixed(_:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerRadius *)containerConcentricRadiusWithMinimum:(CGFloat)minimumRadius __attribute__((swift_name("containerConcentric(_:)"))) { AppKitPlaceholder(__func__); }
+ (NSViewCornerRadius *)containerConcentricRadius { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSViewCornerConfiguration
+ (nonnull NSViewCornerConfiguration *)configurationWithRadius:(nonnull NSViewCornerRadius *)radius __attribute__((swift_name("corners(radius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithTopLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius topRightRadius:(nullable NSViewCornerRadius *)topRightRadius bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius __attribute__((swift_name("corners(topLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:)"))) { AppKitPlaceholder(__func__); }
+ (NSViewCornerConfiguration *)capsuleCornerConfiguration { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)capsuleCornerConfigurationWithMaximumRadius:(CGFloat)maximumRadius __attribute__((swift_name("capsule(maximumRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformRadius:(nonnull NSViewCornerRadius *)radius __attribute__((swift_name("uniformCorners(radius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformRadius:(nonnull NSViewCornerRadius *)radius topLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius topRightRadius:(nullable NSViewCornerRadius *)topRightRadius bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius __attribute__((swift_name("uniformCorners(radius:topLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformTopRadius:(nonnull NSViewCornerRadius *)topRadius bottomRadius:(nonnull NSViewCornerRadius *)bottomRadius __attribute__((swift_name("uniformEdges(topRadius:bottomRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformLeftRadius:(nonnull NSViewCornerRadius *)leftRadius rightRadius:(nonnull NSViewCornerRadius *)rightRadius __attribute__((swift_name("uniformEdges(leftRadius:rightRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformTopRadius:(nonnull NSViewCornerRadius *)topRadius bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius __attribute__((swift_name("uniformTopRadius(_:bottomLeftRadius:bottomRightRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformBottomRadius:(nonnull NSViewCornerRadius *)bottomRadius topLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius topRightRadius:(nullable NSViewCornerRadius *)topRightRadius __attribute__((swift_name("uniformBottomRadius(_:topLeftRadius:topRightRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformLeftRadius:(nonnull NSViewCornerRadius *)leftRadius topRightRadius:(nullable NSViewCornerRadius *)topRightRadius bottomRightRadius:(nullable NSViewCornerRadius *)bottomRightRadius __attribute__((swift_name("uniformLeftRadius(_:topRightRadius:bottomRightRadius:)"))) { AppKitPlaceholder(__func__); }
+ (nonnull NSViewCornerConfiguration *)configurationWithUniformRightRadius:(nonnull NSViewCornerRadius *)rightRadius topLeftRadius:(nullable NSViewCornerRadius *)topLeftRadius bottomLeftRadius:(nullable NSViewCornerRadius *)bottomLeftRadius __attribute__((swift_name("uniformRightRadius(_:topLeftRadius:bottomLeftRadius:)"))) { AppKitPlaceholder(__func__); }
@end

@implementation NSViewCornerRadii
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSViewLayoutRegion
+ (nonnull NSViewLayoutRegion *)safeAreaLayoutRegionWithCornerAdaptation:(NSViewLayoutRegionAdaptivityAxis)adaptivityAxis { AppKitPlaceholder(__func__); }
+ (nonnull NSViewLayoutRegion *)marginsLayoutRegionWithCornerAdaptation:(NSViewLayoutRegionAdaptivityAxis)adaptivityAxis { AppKitPlaceholder(__func__); }
@end

@implementation NSWindowTab
@end

@implementation NSWindowTabGroup
- (void)addWindow:(nonnull NSWindow *)window { AppKitPlaceholder(__func__); }
- (void)insertWindow:(nonnull NSWindow *)window atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeWindow:(nonnull NSWindow *)window { AppKitPlaceholder(__func__); }
@end

@implementation NSWindowController
- (nonnull instancetype)initWithWindow:(nullable NSWindow *)window { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithWindowNibName:(nonnull NSNibName)windowNibName { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithWindowNibName:(nonnull NSNibName)windowNibName owner:(nonnull id)owner { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithWindowNibPath:(nonnull NSString *)windowNibPath owner:(nonnull id)owner { AppKitPlaceholder(__func__); }
- (void)setDocumentEdited:(BOOL)dirtyFlag { AppKitPlaceholder(__func__); }
- (void)synchronizeWindowTitleWithDocumentName { AppKitPlaceholder(__func__); }
- (nonnull NSString *)windowTitleForDocumentDisplayName:(nonnull NSString *)displayName { AppKitPlaceholder(__func__); }
- (void)windowWillLoad { AppKitPlaceholder(__func__); }
- (void)windowDidLoad { AppKitPlaceholder(__func__); }
- (void)loadWindow { AppKitPlaceholder(__func__); }
- (void)close { AppKitPlaceholder(__func__); }
- (void)showWindow:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSComboBox
- (void)reloadData { AppKitPlaceholder(__func__); }
- (void)noteNumberOfItemsChanged { AppKitPlaceholder(__func__); }
- (void)scrollItemAtIndexToTop:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)scrollItemAtIndexToVisible:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)selectItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)deselectItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
@dynamic delegate;
- (void)addItemWithObjectValue:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)addItemsWithObjectValues:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (void)insertItemWithObjectValue:(nonnull id)object atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeItemWithObjectValue:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)removeItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeAllItems { AppKitPlaceholder(__func__); }
- (void)selectItemWithObjectValue:(nullable id)object { AppKitPlaceholder(__func__); }
- (nonnull id)itemObjectValueAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithObjectValue:(nonnull id)object { AppKitPlaceholder(__func__); }
@end

@implementation NSComboBoxCell
- (void)reloadData { AppKitPlaceholder(__func__); }
- (void)noteNumberOfItemsChanged { AppKitPlaceholder(__func__); }
- (void)scrollItemAtIndexToTop:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)scrollItemAtIndexToVisible:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)selectItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)deselectItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nullable NSString *)completedString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (void)addItemWithObjectValue:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)addItemsWithObjectValues:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (void)insertItemWithObjectValue:(nonnull id)object atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeItemWithObjectValue:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)removeItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeAllItems { AppKitPlaceholder(__func__); }
- (void)selectItemWithObjectValue:(nullable id)object { AppKitPlaceholder(__func__); }
- (nonnull id)itemObjectValueAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfItemWithObjectValue:(nonnull id)object { AppKitPlaceholder(__func__); }
@end

@implementation NSComboButton
+ (nonnull instancetype)comboButtonWithTitle:(nonnull NSString *)title menu:(nullable NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)comboButtonWithImage:(nonnull NSImage *)image menu:(nullable NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)comboButtonWithTitle:(nonnull NSString *)title image:(nonnull NSImage *)image menu:(nullable NSMenu *)menu target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
@end

@implementation NSInputManager
+ (null_unspecified NSInputManager *)currentInputManager { AppKitPlaceholder(__func__); }
+ (void)cycleToNextInputLanguage:(nullable id)sender { AppKitPlaceholder(__func__); }
+ (void)cycleToNextInputServerInLanguage:(nullable id)sender { AppKitPlaceholder(__func__); }
- (null_unspecified NSInputManager *)initWithName:(null_unspecified NSString *)inputServerName host:(null_unspecified NSString *)hostName { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)localizedInputManagerName { AppKitPlaceholder(__func__); }
- (void)markedTextAbandoned:(null_unspecified id)cli { AppKitPlaceholder(__func__); }
- (void)markedTextSelectionChanged:(NSRange)newSel client:(null_unspecified id)cli { AppKitPlaceholder(__func__); }
- (BOOL)wantsToInterpretAllKeystrokes { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)language { AppKitPlaceholder(__func__); }
- (null_unspecified NSImage *)image { AppKitPlaceholder(__func__); }
- (null_unspecified NSInputServer *)server { AppKitPlaceholder(__func__); }
- (BOOL)wantsToHandleMouseEvents { AppKitPlaceholder(__func__); }
- (BOOL)handleMouseEvent:(null_unspecified NSEvent *)mouseEvent { AppKitPlaceholder(__func__); }
- (BOOL)wantsToDelayTextChangeNotifications { AppKitPlaceholder(__func__); }
- (void)insertText:(id)string { AppKitPlaceholder(__func__); }
- (void)doCommandBySelector:(SEL)selector { AppKitPlaceholder(__func__); }
- (void)setMarkedText:(id)string selectedRange:(NSRange)selRange { AppKitPlaceholder(__func__); }
- (void)unmarkText { AppKitPlaceholder(__func__); }
- (BOOL)hasMarkedText { AppKitPlaceholder(__func__); }
- (NSInteger)conversationIdentifier { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedSubstringFromRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)markedRange { AppKitPlaceholder(__func__); }
- (NSRange)selectedRange { AppKitPlaceholder(__func__); }
- (NSRect)firstRectForCharacterRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIndexForPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSArray *)validAttributesForMarkedText { AppKitPlaceholder(__func__); }
@end

@implementation NSTextAttachmentViewProvider
- (nonnull instancetype)initWithTextAttachment:(nonnull NSTextAttachment *)textAttachment parentView:(nullable NSView *)parentView textLayoutManager:(nullable NSTextLayoutManager *)textLayoutManager location:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (void)loadView { AppKitPlaceholder(__func__); }
- (CGRect)attachmentBoundsForAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position { AppKitPlaceholder(__func__); }
@end

@implementation NSTextAttachmentCell
- (BOOL)wantsToTrackMouse { AppKitPlaceholder(__func__); }
- (NSPoint)cellBaselineOffset { AppKitPlaceholder(__func__); }
- (NSTextAttachment *)attachment { AppKitPlaceholder(__func__); }
- (void)setAttachment:(NSTextAttachment *)value { AppKitPlaceholder(__func__); }
- (void)drawWithFrame:(NSRect)cellFrame inView:(nullable NSView *)controlView characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (void)drawWithFrame:(NSRect)cellFrame inView:(nullable NSView *)controlView characterIndex:(NSUInteger)charIndex layoutManager:(nonnull NSLayoutManager *)layoutManager { AppKitPlaceholder(__func__); }
- (BOOL)wantsToTrackMouseForEvent:(nonnull NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(nullable NSView *)controlView atCharacterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (BOOL)trackMouse:(nonnull NSEvent *)theEvent inRect:(NSRect)cellFrame ofView:(nullable NSView *)controlView atCharacterIndex:(NSUInteger)charIndex untilMouseUp:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSRect)cellFrameForTextContainer:(nonnull NSTextContainer *)textContainer proposedLineFragment:(NSRect)lineFrag glyphPosition:(NSPoint)position characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
@end

@implementation NSTextViewportLayoutController
- (nonnull instancetype)initWithTextLayoutManager:(nonnull NSTextLayoutManager *)textLayoutManager { AppKitPlaceholder(__func__); }
- (void)layoutViewport { AppKitPlaceholder(__func__); }
- (CGFloat)relocateViewportToTextLocation:(nonnull id<NSTextLocation>)textLocation { AppKitPlaceholder(__func__); }
- (void)adjustViewportByVerticalOffset:(CGFloat)verticalOffset { AppKitPlaceholder(__func__); }
@end

@implementation NSTextView
- (nonnull instancetype)initWithFrame:(NSRect)frameRect textContainer:(nullable NSTextContainer *)container { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initUsingTextLayoutManager:(BOOL)usingTextLayoutManager { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)textViewUsingTextLayoutManager:(BOOL)usingTextLayoutManager { AppKitPlaceholder(__func__); }
- (void)replaceTextContainer:(nonnull NSTextContainer *)newContainer { AppKitPlaceholder(__func__); }
- (void)invalidateTextContainerOrigin { AppKitPlaceholder(__func__); }
- (void)insertText:(nonnull id)insertString { AppKitPlaceholder(__func__); }
- (void)setConstrainedFrameSize:(NSSize)desiredSize { AppKitPlaceholder(__func__); }
- (void)setAlignment:(NSTextAlignment)alignment range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)setBaseWritingDirection:(NSWritingDirection)writingDirection range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)turnOffKerning:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)tightenKerning:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)loosenKerning:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)useStandardKerning:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)turnOffLigatures:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)useStandardLigatures:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)useAllLigatures:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)raiseBaseline:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)lowerBaseline:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggleTraditionalCharacterShape:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)outline:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)performFindPanelAction:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)alignJustified:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)changeColor:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)changeAttributes:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)changeDocumentBackgroundColor:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontSpacingPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontLinkPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontListPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontTablePanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler didMoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler didRemoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler didAddMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (BOOL)rulerView:(nonnull NSRulerView *)ruler shouldMoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (BOOL)rulerView:(nonnull NSRulerView *)ruler shouldAddMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (CGFloat)rulerView:(nonnull NSRulerView *)ruler willMoveMarker:(nonnull NSRulerMarker *)marker toLocation:(CGFloat)location { AppKitPlaceholder(__func__); }
- (BOOL)rulerView:(nonnull NSRulerView *)ruler shouldRemoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (CGFloat)rulerView:(nonnull NSRulerView *)ruler willAddMarker:(nonnull NSRulerMarker *)marker atLocation:(CGFloat)location { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler handleMouseDown:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)setNeedsDisplayInRect:(NSRect)rect avoidAdditionalLayout:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)drawInsertionPointInRect:(NSRect)rect color:(nonnull NSColor *)color turnedOn:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)drawViewBackgroundInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)updateRuler { AppKitPlaceholder(__func__); }
- (void)updateFontPanel { AppKitPlaceholder(__func__); }
- (void)updateDragTypeRegistration { AppKitPlaceholder(__func__); }
- (NSRange)selectionRangeForProposedRange:(NSRange)proposedCharRange granularity:(NSSelectionGranularity)granularity { AppKitPlaceholder(__func__); }
- (void)clickedOnLink:(nonnull id)link atIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (void)startSpeaking:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)stopSpeaking:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)setLayoutOrientation:(NSTextLayoutOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)changeLayoutOrientation:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIndexForInsertionAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
+ (BOOL)stronglyReferencesTextStorage { AppKitPlaceholder(__func__); }
- (BOOL)performValidatedReplacementInRange:(NSRange)range withAttributedString:(nonnull NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { AppKitPlaceholder(__func__); }
- (NSTextContentType)contentType { AppKitPlaceholder(__func__); }
- (void)setContentType:(NSTextContentType)value { AppKitPlaceholder(__func__); }
- (void)doCommandBySelector:(SEL)selector { AppKitPlaceholder(__func__); }
- (void)setMarkedText:(id)string selectedRange:(NSRange)selRange { AppKitPlaceholder(__func__); }
- (void)unmarkText { AppKitPlaceholder(__func__); }
- (BOOL)hasMarkedText { AppKitPlaceholder(__func__); }
- (NSInteger)conversationIdentifier { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedSubstringFromRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)markedRange { AppKitPlaceholder(__func__); }
- (NSRect)firstRectForCharacterRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIndexForPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSArray *)validAttributesForMarkedText { AppKitPlaceholder(__func__); }
- (void)insertText:(nonnull id)string replacementRange:(NSRange)replacementRange { AppKitPlaceholder(__func__); }
- (void)setMarkedText:(nonnull id)string selectedRange:(NSRange)selectedRange replacementRange:(NSRange)replacementRange { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)attributedSubstringForProposedRange:(NSRange)range actualRange:(nullable NSRangePointer)actualRange { AppKitPlaceholder(__func__); }
- (NSRect)firstRectForCharacterRange:(NSRange)range actualRange:(nullable NSRangePointer)actualRange { AppKitPlaceholder(__func__); }
- (NSTextLayoutOrientation)layoutOrientation { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSTableView
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)noteHeightOfRowsWithIndexesChanged:(nonnull NSIndexSet *)indexSet { AppKitPlaceholder(__func__); }
- (void)addTableColumn:(nonnull NSTableColumn *)tableColumn { AppKitPlaceholder(__func__); }
- (void)removeTableColumn:(nonnull NSTableColumn *)tableColumn { AppKitPlaceholder(__func__); }
- (void)moveColumn:(NSInteger)oldIndex toColumn:(NSInteger)newIndex { AppKitPlaceholder(__func__); }
- (NSInteger)columnWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nullable NSTableColumn *)tableColumnWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)tile { AppKitPlaceholder(__func__); }
- (void)sizeToFit { AppKitPlaceholder(__func__); }
- (void)sizeLastColumnToFit { AppKitPlaceholder(__func__); }
- (void)scrollRowToVisible:(NSInteger)row { AppKitPlaceholder(__func__); }
- (void)scrollColumnToVisible:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)reloadData { AppKitPlaceholder(__func__); }
- (void)noteNumberOfRowsChanged { AppKitPlaceholder(__func__); }
- (void)reloadDataForRowIndexes:(nonnull NSIndexSet *)rowIndexes columnIndexes:(nonnull NSIndexSet *)columnIndexes { AppKitPlaceholder(__func__); }
- (void)setIndicatorImage:(nullable NSImage *)image inTableColumn:(nonnull NSTableColumn *)tableColumn { AppKitPlaceholder(__func__); }
- (nullable NSImage *)indicatorImageInTableColumn:(nonnull NSTableColumn *)tableColumn { AppKitPlaceholder(__func__); }
- (BOOL)canDragRowsWithIndexes:(nonnull NSIndexSet *)rowIndexes atPoint:(NSPoint)mouseDownPoint { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)dragImageForRowsWithIndexes:(nonnull NSIndexSet *)dragRows tableColumns:(nonnull NSArray<NSTableColumn *> *)tableColumns event:(nonnull NSEvent *)dragEvent offset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal { AppKitPlaceholder(__func__); }
- (void)setDropRow:(NSInteger)row dropOperation:(NSTableViewDropOperation)dropOperation { AppKitPlaceholder(__func__); }
- (void)selectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)deselectAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectColumnIndexes:(nonnull NSIndexSet *)indexes byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
- (void)selectRowIndexes:(nonnull NSIndexSet *)indexes byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
- (void)deselectColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)deselectRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (BOOL)isColumnSelected:(NSInteger)column { AppKitPlaceholder(__func__); }
- (BOOL)isRowSelected:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRect)rectOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSRect)rectOfRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (nonnull NSIndexSet *)columnIndexesInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRange)rowsInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSInteger)columnAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSInteger)rowAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRect)frameOfCellAtColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (void)editColumn:(NSInteger)column row:(NSInteger)row withEvent:(nullable NSEvent *)event select:(BOOL)select { AppKitPlaceholder(__func__); }
- (void)drawRow:(NSInteger)row clipRect:(NSRect)clipRect { AppKitPlaceholder(__func__); }
- (void)highlightSelectionInClipRect:(NSRect)clipRect { AppKitPlaceholder(__func__); }
- (void)drawGridInClipRect:(NSRect)clipRect { AppKitPlaceholder(__func__); }
- (void)drawBackgroundInClipRect:(NSRect)clipRect { AppKitPlaceholder(__func__); }
- (nullable __kindof NSView *)viewAtColumn:(NSInteger)column row:(NSInteger)row makeIfNecessary:(BOOL)makeIfNecessary { AppKitPlaceholder(__func__); }
- (nullable __kindof NSTableRowView *)rowViewAtRow:(NSInteger)row makeIfNecessary:(BOOL)makeIfNecessary { AppKitPlaceholder(__func__); }
- (NSInteger)rowForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (NSInteger)columnForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nullable __kindof NSView *)makeViewWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier owner:(nullable id)owner { AppKitPlaceholder(__func__); }
- (void)enumerateAvailableRowViewsUsingBlock:(nonnull void (^)(__kindof NSTableRowView * _Nonnull __strong, NSInteger))handler { AppKitPlaceholder(__func__); }
- (void)beginUpdates { AppKitPlaceholder(__func__); }
- (void)endUpdates { AppKitPlaceholder(__func__); }
- (void)insertRowsAtIndexes:(nonnull NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)animationOptions { AppKitPlaceholder(__func__); }
- (void)removeRowsAtIndexes:(nonnull NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)animationOptions { AppKitPlaceholder(__func__); }
- (void)moveRowAtIndex:(NSInteger)oldIndex toIndex:(NSInteger)newIndex { AppKitPlaceholder(__func__); }
- (void)hideRowsAtIndexes:(nonnull NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)rowAnimation { AppKitPlaceholder(__func__); }
- (void)unhideRowsAtIndexes:(nonnull NSIndexSet *)indexes withAnimation:(NSTableViewAnimationOptions)rowAnimation { AppKitPlaceholder(__func__); }
- (void)registerNib:(nullable NSNib *)nib forIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)didAddRowView:(nonnull NSTableRowView *)rowView forRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (void)didRemoveRowView:(nonnull NSTableRowView *)rowView forRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSTableCellView
@end

@implementation NSTableColumn
- (nonnull instancetype)initWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)sizeToFit { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTableHeaderCell
- (void)drawSortIndicatorWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView ascending:(BOOL)ascending priority:(NSInteger)priority { AppKitPlaceholder(__func__); }
- (NSRect)sortIndicatorRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
@end

@implementation NSTableHeaderView
- (NSRect)headerRectOfColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (NSInteger)columnAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
@end

@implementation NSTableRowView
- (void)drawBackgroundInRect:(NSRect)dirtyRect { AppKitPlaceholder(__func__); }
- (void)drawSelectionInRect:(NSRect)dirtyRect { AppKitPlaceholder(__func__); }
- (void)drawSeparatorInRect:(NSRect)dirtyRect { AppKitPlaceholder(__func__); }
- (void)drawDraggingDestinationFeedbackInRect:(NSRect)dirtyRect { AppKitPlaceholder(__func__); }
- (nullable id)viewAtColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
@end

@implementation NSTableViewDiffableDataSource
- (nonnull instancetype)initWithTableView:(nonnull NSTableView *)tableView cellProvider:(nonnull NSTableViewDiffableDataSourceCellProvider)cellProvider { AppKitPlaceholder(__func__); }
- (nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot { AppKitPlaceholder(__func__); }
- (void)applySnapshot:(nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot animatingDifferences:(BOOL)animatingDifferences { AppKitPlaceholder(__func__); }
- (void)applySnapshot:(nonnull NSDiffableDataSourceSnapshot<id,id> *)snapshot animatingDifferences:(BOOL)animatingDifferences completion:(void (^ _Nullable __strong)(void))completion { AppKitPlaceholder(__func__); }
- (nullable id)itemIdentifierForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForItemIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
- (nullable id)sectionIdentifierForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForSectionIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
@end

@implementation NSTableViewRowAction
+ (nonnull instancetype)rowActionWithStyle:(NSTableViewRowActionStyle)style title:(nonnull NSString *)title handler:(nonnull void (^)(NSTableViewRowAction * _Nonnull __strong, NSInteger))handler { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSOutlineView
- (BOOL)isExpandable:(nullable id)item { AppKitPlaceholder(__func__); }
- (NSInteger)numberOfChildrenOfItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (nullable id)child:(NSInteger)index ofItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (void)expandItem:(nullable id)item expandChildren:(BOOL)expandChildren { AppKitPlaceholder(__func__); }
- (void)expandItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (void)collapseItem:(nullable id)item collapseChildren:(BOOL)collapseChildren { AppKitPlaceholder(__func__); }
- (void)collapseItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (void)reloadItem:(nullable id)item reloadChildren:(BOOL)reloadChildren { AppKitPlaceholder(__func__); }
- (void)reloadItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (nullable id)parentForItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (NSInteger)childIndexForItem:(nonnull id)item { AppKitPlaceholder(__func__); }
- (nullable id)itemAtRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (NSInteger)levelForItem:(nullable id)item { AppKitPlaceholder(__func__); }
- (NSInteger)levelForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (BOOL)isItemExpanded:(nullable id)item { AppKitPlaceholder(__func__); }
- (NSRect)frameOfOutlineCellAtRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (void)setDropItem:(nullable id)item dropChildIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (BOOL)shouldCollapseAutoExpandedItemsForDeposited:(BOOL)deposited { AppKitPlaceholder(__func__); }
- (void)insertItemsAtIndexes:(nonnull NSIndexSet *)indexes inParent:(nullable id)parent withAnimation:(NSTableViewAnimationOptions)animationOptions { AppKitPlaceholder(__func__); }
- (void)removeItemsAtIndexes:(nonnull NSIndexSet *)indexes inParent:(nullable id)parent withAnimation:(NSTableViewAnimationOptions)animationOptions { AppKitPlaceholder(__func__); }
- (void)moveItemAtIndex:(NSInteger)fromIndex inParent:(nullable id)oldParent toIndex:(NSInteger)toIndex inParent:(nullable id)newParent { AppKitPlaceholder(__func__); }
@end

@implementation NSTextSelection
- (nonnull instancetype)initWithRanges:(nonnull NSArray<NSTextRange *> *)textRanges affinity:(NSTextSelectionAffinity)affinity granularity:(NSTextSelectionGranularity)granularity { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithRange:(nonnull NSTextRange *)range affinity:(NSTextSelectionAffinity)affinity granularity:(NSTextSelectionGranularity)granularity { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithLocation:(nonnull id<NSTextLocation>)location affinity:(NSTextSelectionAffinity)affinity { AppKitPlaceholder(__func__); }
- (nonnull NSTextSelection *)textSelectionWithTextRanges:(nonnull NSArray<NSTextRange *> *)textRanges { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTextSelectionNavigation
- (nonnull instancetype)initWithDataSource:(nonnull id<NSTextSelectionDataSource>)dataSource { AppKitPlaceholder(__func__); }
- (void)flushLayoutCache { AppKitPlaceholder(__func__); }
- (nullable NSTextSelection *)destinationSelectionForTextSelection:(nonnull NSTextSelection *)textSelection direction:(NSTextSelectionNavigationDirection)direction destination:(NSTextSelectionNavigationDestination)destination extending:(BOOL)extending confined:(BOOL)confined { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSTextSelection *> *)textSelectionsInteractingAtPoint:(CGPoint)point inContainerAtLocation:(nonnull id<NSTextLocation>)containerLocation anchors:(nonnull NSArray<NSTextSelection *> *)anchors modifiers:(NSTextSelectionNavigationModifier)modifiers selecting:(BOOL)selecting bounds:(CGRect)bounds { AppKitPlaceholder(__func__); }
- (nonnull NSTextSelection *)textSelectionForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingTextSelection:(nonnull NSTextSelection *)textSelection { AppKitPlaceholder(__func__); }
- (nullable NSTextSelection *)textSelectionForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingPoint:(CGPoint)point inContainerAtLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)resolvedInsertionLocationForTextSelection:(nonnull NSTextSelection *)textSelection writingDirection:(NSTextSelectionNavigationWritingDirection)writingDirection { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSTextRange *> *)deletionRangesForTextSelection:(nonnull NSTextSelection *)textSelection direction:(NSTextSelectionNavigationDirection)direction destination:(NSTextSelectionNavigationDestination)destination allowsDecomposition:(BOOL)allowsDecomposition { AppKitPlaceholder(__func__); }
@end

@implementation NSTextSelectionManager
@end

@implementation NSInputServer
- (nonnull instancetype)initWithDelegate:(null_unspecified id)delegate name:(null_unspecified NSString *)name { AppKitPlaceholder(__func__); }
- (BOOL)mouseDownOnCharacterIndex:(NSUInteger)index atCoordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { AppKitPlaceholder(__func__); }
- (BOOL)mouseDraggedOnCharacterIndex:(NSUInteger)index atCoordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { AppKitPlaceholder(__func__); }
- (void)mouseUpOnCharacterIndex:(NSUInteger)index atCoordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { AppKitPlaceholder(__func__); }
- (void)insertText:(id)string client:(id)sender { AppKitPlaceholder(__func__); }
- (void)doCommandBySelector:(SEL)selector client:(id)sender { AppKitPlaceholder(__func__); }
- (void)markedTextAbandoned:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)markedTextSelectionChanged:(NSRange)newSel client:(id)sender { AppKitPlaceholder(__func__); }
- (void)terminate:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)canBeDisabled { AppKitPlaceholder(__func__); }
- (BOOL)wantsToInterpretAllKeystrokes { AppKitPlaceholder(__func__); }
- (BOOL)wantsToHandleMouseEvents { AppKitPlaceholder(__func__); }
- (BOOL)wantsToDelayTextChangeNotifications { AppKitPlaceholder(__func__); }
- (void)inputClientBecomeActive:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)inputClientResignActive:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)inputClientEnabled:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)inputClientDisabled:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)activeConversationWillChange:(id)sender fromOldConversation:(NSInteger)oldConversation { AppKitPlaceholder(__func__); }
- (void)activeConversationChanged:(id)sender toNewConversation:(NSInteger)newConversation { AppKitPlaceholder(__func__); }
@end

@implementation NSStringDrawingContext
@end

@implementation NSRulerMarker
- (nonnull instancetype)initWithRulerView:(nonnull NSRulerView *)ruler markerLocation:(CGFloat)location image:(nonnull NSImage *)image imageOrigin:(NSPoint)imageOrigin { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)drawRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (BOOL)trackMouse:(nonnull NSEvent *)mouseDownEvent adding:(BOOL)isAdding { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSRulerView
+ (void)registerUnitWithName:(nonnull NSRulerViewUnitName)unitName abbreviation:(nonnull NSString *)abbreviation unitToPointsConversionFactor:(CGFloat)conversionFactor stepUpCycle:(nonnull NSArray<NSNumber *> *)stepUpCycle stepDownCycle:(nonnull NSArray<NSNumber *> *)stepDownCycle { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithScrollView:(nullable NSScrollView *)scrollView orientation:(NSRulerOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)addMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (void)removeMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (BOOL)trackMarker:(nonnull NSRulerMarker *)marker withMouseEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)moveRulerlineFromLocation:(CGFloat)oldLocation toLocation:(CGFloat)newLocation { AppKitPlaceholder(__func__); }
- (void)invalidateHashMarks { AppKitPlaceholder(__func__); }
- (void)drawHashMarksAndLabelsInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)drawMarkersInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
@dynamic flipped;
@end

@implementation NSSecureTextField
@end

@implementation NSSecureTextFieldCell
@end

@implementation NSProgressIndicator
- (void)incrementBy:(double)delta { AppKitPlaceholder(__func__); }
- (void)startAnimation:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)stopAnimation:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)sizeToFit { AppKitPlaceholder(__func__); }
@end

@implementation NSTabView
- (void)selectTabViewItem:(nullable NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (void)selectTabViewItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)selectTabViewItemWithIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
- (void)takeSelectedTabViewItemFromSender:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectFirstTabViewItem:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectLastTabViewItem:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectNextTabViewItem:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectPreviousTabViewItem:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)addTabViewItem:(nonnull NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (void)insertTabViewItem:(nonnull NSTabViewItem *)tabViewItem atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeTabViewItem:(nonnull NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (nullable NSTabViewItem *)tabViewItemAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfTabViewItem:(nonnull NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (nonnull NSTabViewItem *)tabViewItemAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfTabViewItemWithIdentifier:(nonnull id)identifier { AppKitPlaceholder(__func__); }
@end

@implementation NSTabViewController
- (void)addTabViewItem:(nonnull NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (void)insertTabViewItem:(nonnull NSTabViewItem *)tabViewItem atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeTabViewItem:(nonnull NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (nullable NSTabViewItem *)tabViewItemForViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (void)viewDidLoad { AppKitPlaceholder(__func__); }
- (void)tabView:(nonnull NSTabView *)tabView willSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (void)tabView:(nonnull NSTabView *)tabView didSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (BOOL)tabView:(nonnull NSTabView *)tabView shouldSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem { AppKitPlaceholder(__func__); }
- (nullable NSToolbarItem *)toolbar:(nonnull NSToolbar *)toolbar itemForItemIdentifier:(nonnull NSToolbarItemIdentifier)itemIdentifier willBeInsertedIntoToolbar:(BOOL)flag { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSToolbarItemIdentifier> *)toolbarDefaultItemIdentifiers:(nonnull NSToolbar *)toolbar { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSToolbarItemIdentifier> *)toolbarAllowedItemIdentifiers:(nonnull NSToolbar *)toolbar { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSToolbarItemIdentifier> *)toolbarSelectableItemIdentifiers:(nonnull NSToolbar *)toolbar { AppKitPlaceholder(__func__); }
@end

@implementation NSTabViewItem
+ (nonnull instancetype)tabViewItemWithViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithIdentifier:(nullable id)identifier { AppKitPlaceholder(__func__); }
- (void)drawLabel:(BOOL)shouldTruncateLabel inRect:(NSRect)labelRect { AppKitPlaceholder(__func__); }
- (NSSize)sizeOfLabel:(BOOL)computeMin { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSPICTImageRep
+ (nullable instancetype)imageRepWithData:(nonnull NSData *)pictData { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)pictData { AppKitPlaceholder(__func__); }
@end

@implementation NSStatusBar
+ (NSStatusBar *)systemStatusBar { AppKitPlaceholder(__func__); }
- (nonnull NSStatusItem *)statusItemWithLength:(CGFloat)length { AppKitPlaceholder(__func__); }
- (void)removeStatusItem:(nonnull NSStatusItem *)item { AppKitPlaceholder(__func__); }
@end

@implementation NSStatusBarButton
@end

@implementation NSStatusItem
@end

@implementation NSStatusItemExpandedInterfaceSession
- (void)cancel { AppKitPlaceholder(__func__); }
@end

@implementation NSSound
+ (nullable NSSound *)soundNamed:(nonnull NSSoundName)name { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url byReference:(BOOL)byRef { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithContentsOfFile:(nonnull NSString *)path byReference:(BOOL)byRef { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
- (BOOL)setName:(nullable NSSoundName)string { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)soundUnfilteredTypes { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (void)writeToPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (BOOL)play { AppKitPlaceholder(__func__); }
- (BOOL)pause { AppKitPlaceholder(__func__); }
- (BOOL)resume { AppKitPlaceholder(__func__); }
- (BOOL)stop { AppKitPlaceholder(__func__); }
- (void)setChannelMapping:(null_unspecified NSArray *)channelMapping { AppKitPlaceholder(__func__); }
- (null_unspecified NSArray *)channelMapping { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSMovie
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithMovie:(nonnull QTMovie *)movie { AppKitPlaceholder(__func__); }
- (nullable QTMovie *)QTMovie { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSPDFImageRep
+ (nullable instancetype)imageRepWithData:(nonnull NSData *)pdfData { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)pdfData { AppKitPlaceholder(__func__); }
@end

@implementation NSDrawer
- (nonnull instancetype)initWithContentSize:(NSSize)contentSize preferredEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (void)open { AppKitPlaceholder(__func__); }
- (void)openOnEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (void)close { AppKitPlaceholder(__func__); }
- (void)open:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)close:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggle:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLPixelFormat
- (nullable NSOpenGLPixelFormat *)initWithCGLPixelFormatObj:(nonnull CGLPixelFormatObj)format { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithAttributes:(nonnull const NSOpenGLPixelFormatAttribute *)attribs { AppKitPlaceholder(__func__); }
- (nullable id)initWithData:(null_unspecified NSData *)attribs { AppKitPlaceholder(__func__); }
- (null_unspecified NSData *)attributes { AppKitPlaceholder(__func__); }
- (void)setAttributes:(null_unspecified NSData *)attribs { AppKitPlaceholder(__func__); }
- (void)getValues:(nonnull GLint *)vals forAttribute:(NSOpenGLPixelFormatAttribute)attrib forVirtualScreen:(GLint)screen { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLPixelBuffer
- (nullable instancetype)initWithTextureTarget:(GLenum)target textureInternalFormat:(GLenum)format textureMaxMipMapLevel:(GLint)maxLevel pixelsWide:(GLsizei)pixelsWide pixelsHigh:(GLsizei)pixelsHigh { AppKitPlaceholder(__func__); }
- (nullable NSOpenGLPixelBuffer *)initWithCGLPBufferObj:(nonnull CGLPBufferObj)pbuffer { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLContext
- (nullable instancetype)initWithFormat:(nonnull NSOpenGLPixelFormat *)format shareContext:(nullable NSOpenGLContext *)share { AppKitPlaceholder(__func__); }
- (nullable NSOpenGLContext *)initWithCGLContextObj:(nonnull CGLContextObj)context { AppKitPlaceholder(__func__); }
- (void)setFullScreen { AppKitPlaceholder(__func__); }
- (void)setOffScreen:(nonnull void *)baseaddr width:(GLsizei)width height:(GLsizei)height rowbytes:(GLint)rowbytes { AppKitPlaceholder(__func__); }
- (void)clearDrawable { AppKitPlaceholder(__func__); }
- (void)update { AppKitPlaceholder(__func__); }
- (void)flushBuffer { AppKitPlaceholder(__func__); }
- (void)makeCurrentContext { AppKitPlaceholder(__func__); }
+ (void)clearCurrentContext { AppKitPlaceholder(__func__); }
+ (NSOpenGLContext *)currentContext { AppKitPlaceholder(__func__); }
- (void)copyAttributesFromContext:(nonnull NSOpenGLContext *)context withMask:(GLbitfield)mask { AppKitPlaceholder(__func__); }
- (void)setValues:(nonnull const GLint *)vals forParameter:(NSOpenGLContextParameter)param { AppKitPlaceholder(__func__); }
- (void)getValues:(nonnull GLint *)vals forParameter:(NSOpenGLContextParameter)param { AppKitPlaceholder(__func__); }
- (void)createTexture:(GLenum)target fromView:(nonnull NSView *)view internalFormat:(GLenum)format { AppKitPlaceholder(__func__); }
- (void)lock { AppKitPlaceholder(__func__); }
- (void)unlock { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLLayer
- (nonnull NSOpenGLPixelFormat *)openGLPixelFormatForDisplayMask:(uint32_t)mask { AppKitPlaceholder(__func__); }
- (nonnull NSOpenGLContext *)openGLContextForPixelFormat:(nonnull NSOpenGLPixelFormat *)pixelFormat { AppKitPlaceholder(__func__); }
- (BOOL)canDrawInOpenGLContext:(nonnull NSOpenGLContext *)context pixelFormat:(nonnull NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(nonnull const CVTimeStamp *)ts { AppKitPlaceholder(__func__); }
- (void)drawInOpenGLContext:(nonnull NSOpenGLContext *)context pixelFormat:(nonnull NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(nonnull const CVTimeStamp *)ts { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLView
+ (nonnull NSOpenGLPixelFormat *)defaultPixelFormat { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithFrame:(NSRect)frameRect pixelFormat:(nullable NSOpenGLPixelFormat *)format { AppKitPlaceholder(__func__); }
- (void)clearGLContext { AppKitPlaceholder(__func__); }
- (void)update { AppKitPlaceholder(__func__); }
- (void)reshape { AppKitPlaceholder(__func__); }
- (void)prepareOpenGL { AppKitPlaceholder(__func__); }
@end

@implementation NSToolbarItemGroup
+ (nonnull instancetype)groupWithItemIdentifier:(nonnull NSToolbarItemIdentifier)itemIdentifier titles:(nonnull NSArray<NSString *> *)titles selectionMode:(NSToolbarItemGroupSelectionMode)selectionMode labels:(nullable NSArray<NSString *> *)labels target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)groupWithItemIdentifier:(nonnull NSToolbarItemIdentifier)itemIdentifier images:(nonnull NSArray<NSImage *> *)images selectionMode:(NSToolbarItemGroupSelectionMode)selectionMode labels:(nullable NSArray<NSString *> *)labels target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
- (void)setSelected:(BOOL)selected atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (BOOL)isSelectedAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
@end

@implementation NSMenuToolbarItem
@end

@implementation NSSharingServicePickerToolbarItem
@end

@implementation NSStepper
@end

@implementation NSStepperCell
@end

@implementation NSGlyphInfo
+ (nullable NSGlyphInfo *)glyphInfoWithCGGlyph:(CGGlyph)glyph forFont:(nonnull NSFont *)font baseString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSShadow
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)set { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTypesetter
- (nonnull NSFont *)substituteFontForFont:(nonnull NSFont *)originalFont { AppKitPlaceholder(__func__); }
- (nullable NSTextTab *)textTabForGlyphLocation:(CGFloat)glyphLocation writingDirection:(NSWritingDirection)direction maxLocation:(CGFloat)maxLocation { AppKitPlaceholder(__func__); }
- (void)setParagraphGlyphRange:(NSRange)paragraphRange separatorGlyphRange:(NSRange)paragraphSeparatorRange { AppKitPlaceholder(__func__); }
- (NSUInteger)layoutParagraphAtPoint:(nonnull NSPointPointer)lineFragmentOrigin { AppKitPlaceholder(__func__); }
- (void)beginParagraph { AppKitPlaceholder(__func__); }
- (void)endParagraph { AppKitPlaceholder(__func__); }
- (void)beginLineWithGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (void)endLineWithGlyphRange:(NSRange)lineGlyphRange { AppKitPlaceholder(__func__); }
- (CGFloat)lineSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (CGFloat)paragraphSpacingBeforeGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (CGFloat)paragraphSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)getLineFragmentRect:(nonnull NSRectPointer)lineFragmentRect usedRect:(nonnull NSRectPointer)lineFragmentUsedRect forParagraphSeparatorGlyphRange:(NSRange)paragraphSeparatorGlyphRange atProposedOrigin:(NSPoint)lineOrigin { AppKitPlaceholder(__func__); }
- (void)setHardInvalidation:(BOOL)flag forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)layoutGlyphsInLayoutManager:(nonnull NSLayoutManager *)layoutManager startingAtGlyphIndex:(NSUInteger)startGlyphIndex maxNumberOfLineFragments:(NSUInteger)maxNumLines nextGlyphIndex:(nonnull NSUInteger *)nextGlyph { AppKitPlaceholder(__func__); }
- (NSRange)layoutCharactersInRange:(NSRange)characterRange forLayoutManager:(nonnull NSLayoutManager *)layoutManager maximumNumberOfLineFragments:(NSUInteger)maxNumLines { AppKitPlaceholder(__func__); }
+ (NSSize)printingAdjustmentInLayoutManager:(nonnull NSLayoutManager *)layoutMgr forNominallySpacedGlyphRange:(NSRange)nominallySpacedGlyphsRange packedGlyphs:(nonnull const unsigned char *)packedGlyphs count:(NSUInteger)packedGlyphsCount { AppKitPlaceholder(__func__); }
- (CGFloat)baselineOffsetInLayoutManager:(nonnull NSLayoutManager *)layoutMgr glyphIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
+ (__kindof NSTypesetter *)sharedSystemTypesetter { AppKitPlaceholder(__func__); }
+ (nonnull id)sharedSystemTypesetterForBehavior:(NSTypesetterBehavior)behavior { AppKitPlaceholder(__func__); }
+ (NSTypesetterBehavior)defaultTypesetterBehavior { AppKitPlaceholder(__func__); }
@end

@implementation NSATSTypesetter
+ (NSATSTypesetter *)sharedTypesetter { AppKitPlaceholder(__func__); }
@end

@implementation NSSearchField
@dynamic delegate;
@end

@implementation NSSearchFieldCell
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)resetSearchButtonCell { AppKitPlaceholder(__func__); }
- (void)resetCancelButtonCell { AppKitPlaceholder(__func__); }
- (NSRect)searchTextRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)searchButtonRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)cancelButtonRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
@end

@implementation NSController
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)objectDidBeginEditing:(nonnull id<NSEditor>)editor { AppKitPlaceholder(__func__); }
- (void)objectDidEndEditing:(nonnull id<NSEditor>)editor { AppKitPlaceholder(__func__); }
- (void)discardEditing { AppKitPlaceholder(__func__); }
- (BOOL)commitEditing { AppKitPlaceholder(__func__); }
- (void)commitEditingWithDelegate:(nullable id)delegate didCommitSelector:(nullable SEL)didCommitSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSObjectController
- (nonnull instancetype)initWithContent:(nullable id)content { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)prepareContent { AppKitPlaceholder(__func__); }
- (nonnull id)newObject { AppKitPlaceholder(__func__); }
- (void)addObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)removeObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)add:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)remove:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSArrayController
- (void)rearrangeObjects { AppKitPlaceholder(__func__); }
- (void)didChangeArrangementCriteria { AppKitPlaceholder(__func__); }
- (nonnull NSArray *)arrangeObjects:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (BOOL)setSelectionIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (BOOL)setSelectionIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (BOOL)addSelectionIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (BOOL)removeSelectionIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (BOOL)setSelectedObjects:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (BOOL)addSelectedObjects:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (BOOL)removeSelectedObjects:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (void)add:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)remove:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)insert:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectNext:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectPrevious:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)addObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)addObjects:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
- (void)insertObject:(nonnull id)object atArrangedObjectIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (void)insertObjects:(nonnull NSArray *)objects atArrangedObjectIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (void)removeObjectAtArrangedObjectIndex:(NSUInteger)index { AppKitPlaceholder(__func__); }
- (void)removeObjectsAtArrangedObjectIndexes:(nonnull NSIndexSet *)indexes { AppKitPlaceholder(__func__); }
- (void)removeObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)removeObjects:(nonnull NSArray *)objects { AppKitPlaceholder(__func__); }
@end

@implementation NSDictionaryControllerKeyValuePair
@end

@implementation NSDictionaryController
- (nonnull NSDictionaryControllerKeyValuePair *)newObject { AppKitPlaceholder(__func__); }
@end

@implementation NSTreeNode
+ (nonnull instancetype)treeNodeWithRepresentedObject:(nullable id)modelObject { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithRepresentedObject:(nullable id)modelObject { AppKitPlaceholder(__func__); }
- (nullable NSTreeNode *)descendantNodeAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (void)sortWithSortDescriptors:(nonnull NSArray<NSSortDescriptor *> *)sortDescriptors recursively:(BOOL)recursively { AppKitPlaceholder(__func__); }
@end

@implementation NSTreeController
- (void)rearrangeObjects { AppKitPlaceholder(__func__); }
- (void)add:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)remove:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)addChild:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)insert:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)insertChild:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)insertObject:(nullable id)object atArrangedObjectIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (void)insertObjects:(nonnull NSArray *)objects atArrangedObjectIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)removeObjectAtArrangedObjectIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (void)removeObjectsAtArrangedObjectIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (BOOL)setSelectionIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (BOOL)setSelectionIndexPath:(nullable NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (BOOL)addSelectionIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (BOOL)removeSelectionIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)moveNode:(nonnull NSTreeNode *)node toIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (void)moveNodes:(nonnull NSArray<NSTreeNode *> *)nodes toIndexPath:(nonnull NSIndexPath *)startingIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSString *)childrenKeyPathForNode:(nonnull NSTreeNode *)node { AppKitPlaceholder(__func__); }
- (nullable NSString *)countKeyPathForNode:(nonnull NSTreeNode *)node { AppKitPlaceholder(__func__); }
- (nullable NSString *)leafKeyPathForNode:(nonnull NSTreeNode *)node { AppKitPlaceholder(__func__); }
@end

@implementation NSUserDefaultsController
+ (NSUserDefaultsController *)sharedUserDefaultsController { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDefaults:(nullable NSUserDefaults *)defaults initialValues:(nullable NSDictionary<NSString *,id> *)initialValues { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)revert:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)save:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)revertToInitialValues:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSTextList
- (nonnull instancetype)initWithMarkerFormat:(nonnull NSTextListMarkerFormat)markerFormat options:(NSTextListOptions)options startingItemNumber:(NSInteger)startingItemNumber { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithMarkerFormat:(nonnull NSTextListMarkerFormat)markerFormat options:(NSUInteger)options { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull NSString *)markerForItemNumber:(NSInteger)itemNumber { AppKitPlaceholder(__func__); }
+ (BOOL)includesTextListMarkers { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTextBlock
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)setValue:(CGFloat)value type:(NSTextBlockValueType)type forDimension:(NSTextBlockDimension)dimension { AppKitPlaceholder(__func__); }
- (CGFloat)valueForDimension:(NSTextBlockDimension)dimension { AppKitPlaceholder(__func__); }
- (NSTextBlockValueType)valueTypeForDimension:(NSTextBlockDimension)dimension { AppKitPlaceholder(__func__); }
- (void)setContentWidth:(CGFloat)contentWidth type:(NSTextBlockValueType)type { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)width type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)width type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge { AppKitPlaceholder(__func__); }
- (CGFloat)widthForLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge { AppKitPlaceholder(__func__); }
- (NSTextBlockValueType)widthValueTypeForLayer:(NSTextBlockLayer)layer rectEdge:(CGRectEdge)rectEdge { AppKitPlaceholder(__func__); }
- (CGFloat)widthForLayer:(NSTextBlockLayer)layer edge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (void)setWidth:(CGFloat)val type:(NSTextBlockValueType)type forLayer:(NSTextBlockLayer)layer edge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (NSTextBlockValueType)widthValueTypeForLayer:(NSTextBlockLayer)layer edge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (void)setBorderColor:(nullable NSColor *)color { AppKitPlaceholder(__func__); }
- (void)setBorderColor:(nullable NSColor *)borderColor rectEdge:(CGRectEdge)rectEdge { AppKitPlaceholder(__func__); }
- (nullable NSColor *)borderColorForRectEdge:(CGRectEdge)rectEdge { AppKitPlaceholder(__func__); }
- (void)setBorderColor:(nullable NSColor *)color forEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (nullable NSColor *)borderColorForEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (NSRect)rectForLayoutAtPoint:(NSPoint)startingPoint inRect:(NSRect)rect textContainer:(nonnull NSTextContainer *)textContainer characterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (NSRect)boundsRectForContentRect:(NSRect)contentRect inRect:(NSRect)rect textContainer:(nonnull NSTextContainer *)textContainer characterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)drawBackgroundWithFrame:(NSRect)frameRect inView:(nullable NSView *)controlView characterRange:(NSRange)charRange layoutManager:(nonnull NSLayoutManager *)layoutManager { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTextTableBlock
- (nonnull instancetype)initWithTable:(nonnull NSTextTable *)table startingRow:(NSInteger)row rowSpan:(NSInteger)rowSpan startingColumn:(NSInteger)column columnSpan:(NSInteger)columnSpan { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSTextTable
- (NSRect)rectForBlock:(nonnull NSTextTableBlock *)block layoutAtPoint:(NSPoint)startingPoint inRect:(NSRect)rect textContainer:(nonnull NSTextContainer *)textContainer characterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (NSRect)boundsRectForBlock:(nonnull NSTextTableBlock *)block contentRect:(NSRect)contentRect inRect:(NSRect)rect textContainer:(nonnull NSTextContainer *)textContainer characterRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (void)drawBackgroundForBlock:(nonnull NSTextTableBlock *)block withFrame:(NSRect)frameRect inView:(nonnull NSView *)controlView characterRange:(NSRange)charRange layoutManager:(nonnull NSLayoutManager *)layoutManager { AppKitPlaceholder(__func__); }
@end

@implementation NSDatePickerCell
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSDatePicker
@end

@implementation NSLevelIndicatorCell
- (nonnull instancetype)initWithLevelIndicatorStyle:(NSLevelIndicatorStyle)levelIndicatorStyle { AppKitPlaceholder(__func__); }
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (double)tickMarkValueAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
@end

@implementation NSLevelIndicator
- (double)tickMarkValueAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
@end

@implementation NSPersistentDocument
- (BOOL)configurePersistentStoreCoordinatorForURL:(nonnull NSURL *)url ofType:(nonnull NSString *)fileType modelConfiguration:(nullable NSString *)configuration storeOptions:(nullable NSDictionary<NSString *,id> *)storeOptions error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nonnull NSString *)persistentStoreTypeForFileType:(nonnull NSString *)fileType { AppKitPlaceholder(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)absoluteURL ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation originalContentsURL:(nullable NSURL *)absoluteOriginalContentsURL error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (BOOL)readFromURL:(nonnull NSURL *)absoluteURL ofType:(nonnull NSString *)typeName error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (BOOL)revertToContentsOfURL:(nonnull NSURL *)inAbsoluteURL ofType:(nonnull NSString *)inTypeName error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
@end

@implementation NSRuleEditor
- (void)reloadCriteria { AppKitPlaceholder(__func__); }
- (void)reloadPredicate { AppKitPlaceholder(__func__); }
- (nullable NSPredicate *)predicateForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (nonnull NSIndexSet *)subrowIndexesForRow:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (nonnull NSArray *)criteriaForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (nonnull NSArray *)displayValuesForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)rowForDisplayValue:(nonnull id)displayValue { AppKitPlaceholder(__func__); }
- (NSRuleEditorRowType)rowTypeForRow:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (NSInteger)parentRowForRow:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (void)addRow:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)insertRowAtIndex:(NSInteger)rowIndex withType:(NSRuleEditorRowType)rowType asSubrowOfRow:(NSInteger)parentRow animate:(BOOL)shouldAnimate { AppKitPlaceholder(__func__); }
- (void)setCriteria:(nonnull NSArray *)criteria andDisplayValues:(nonnull NSArray *)values forRowAtIndex:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (void)removeRowAtIndex:(NSInteger)rowIndex { AppKitPlaceholder(__func__); }
- (void)removeRowsAtIndexes:(nonnull NSIndexSet *)rowIndexes includeSubrows:(BOOL)includeSubrows { AppKitPlaceholder(__func__); }
- (void)selectRowIndexes:(nonnull NSIndexSet *)indexes byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
@end

@implementation NSPredicateEditor
@end

@implementation NSPredicateEditorRowTemplate
- (double)matchForPredicate:(nonnull NSPredicate *)predicate { AppKitPlaceholder(__func__); }
- (void)setPredicate:(nonnull NSPredicate *)predicate { AppKitPlaceholder(__func__); }
- (nonnull NSPredicate *)predicateWithSubpredicates:(nullable NSArray<NSPredicate *> *)subpredicates { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSPredicate *> *)displayableSubpredicatesOfPredicate:(nonnull NSPredicate *)predicate { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithLeftExpressions:(nonnull NSArray<NSExpression *> *)leftExpressions rightExpressions:(nonnull NSArray<NSExpression *> *)rightExpressions modifier:(NSComparisonPredicateModifier)modifier operators:(nonnull NSArray<NSNumber *> *)operators options:(NSUInteger)options { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithLeftExpressions:(nonnull NSArray<NSExpression *> *)leftExpressions rightExpressionAttributeType:(NSAttributeType)attributeType modifier:(NSComparisonPredicateModifier)modifier operators:(nonnull NSArray<NSNumber *> *)operators options:(NSUInteger)options { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCompoundTypes:(nonnull NSArray<NSNumber *> *)compoundTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPredicateEditorRowTemplate *> *)templatesWithAttributeKeyPaths:(nonnull NSArray<NSString *> *)keyPaths inEntityDescription:(nonnull NSEntityDescription *)entityDescription { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSPathCell
+ (Class)pathComponentCellClass { AppKitPlaceholder(__func__); }
- (NSRect)rectOfPathComponentCell:(nonnull NSPathComponentCell *)cell withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nullable NSPathComponentCell *)pathComponentCellAtPoint:(NSPoint)point withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)mouseEntered:(nonnull NSEvent *)event withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)mouseExited:(nonnull NSEvent *)event withFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
@end

@implementation NSPathControl
- (void)setDraggingSourceOperationMask:(NSDragOperation)mask forLocal:(BOOL)isLocal { AppKitPlaceholder(__func__); }
@end

@implementation NSPathComponentCell
@dynamic image;
@end

@implementation NSPathControlItem
@end

@implementation NSPageController
- (void)navigateForwardToObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (void)completeTransition { AppKitPlaceholder(__func__); }
- (void)navigateBack:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)navigateForward:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)takeSelectedIndexFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSTextInputContext
+ (NSTextInputContext *)currentInputContext { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithClient:(nonnull id<NSTextInputClient>)client { AppKitPlaceholder(__func__); }
- (void)activate { AppKitPlaceholder(__func__); }
- (void)deactivate { AppKitPlaceholder(__func__); }
- (BOOL)handleEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)discardMarkedText { AppKitPlaceholder(__func__); }
- (void)invalidateCharacterCoordinates { AppKitPlaceholder(__func__); }
- (void)textInputClientWillStartScrollingOrZooming { AppKitPlaceholder(__func__); }
- (void)textInputClientDidEndScrollingOrZooming { AppKitPlaceholder(__func__); }
- (void)textInputClientDidUpdateSelection { AppKitPlaceholder(__func__); }
- (void)textInputClientDidScroll { AppKitPlaceholder(__func__); }
+ (nullable NSString *)localizedNameForInputSource:(nonnull NSTextInputSourceIdentifier)inputSourceIdentifier { AppKitPlaceholder(__func__); }
@end

@implementation NSTextAlternatives
- (nonnull instancetype)initWithPrimaryString:(nonnull NSString *)primaryString alternativeStrings:(nonnull NSArray<NSString *> *)alternativeStrings { AppKitPlaceholder(__func__); }
- (void)noteSelectedAlternativeString:(nonnull NSString *)alternativeString { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSVisualEffectView
@end

@implementation NSItemBadge
+ (nonnull NSItemBadge *)badgeWithCount:(NSInteger)count { AppKitPlaceholder(__func__); }
+ (nonnull NSItemBadge *)badgeWithText:(nonnull NSString *)text { AppKitPlaceholder(__func__); }
+ (nonnull NSItemBadge *)indicatorBadge { AppKitPlaceholder(__func__); }
@end

@implementation NSTitlebarAccessoryViewController
- (void)viewWillAppear { AppKitPlaceholder(__func__); }
- (void)viewDidAppear { AppKitPlaceholder(__func__); }
- (void)viewDidDisappear { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
@end

@implementation NSDataAsset
- (nullable instancetype)initWithName:(nonnull NSDataAssetName)name { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithName:(nonnull NSDataAssetName)name bundle:(nonnull NSBundle *)bundle { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSHapticFeedbackManager
+ (id<NSHapticFeedbackPerformer>)defaultPerformer { AppKitPlaceholder(__func__); }
@end

@implementation NSAlignmentFeedbackFilter
+ (NSEventMask)inputEventMask { AppKitPlaceholder(__func__); }
- (void)updateWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)updateWithPanRecognizer:(nonnull NSPanGestureRecognizer *)panRecognizer { AppKitPlaceholder(__func__); }
- (nullable id<NSAlignmentFeedbackToken>)alignmentFeedbackTokenForMovementInView:(nullable NSView *)view previousPoint:(NSPoint)previousPoint alignedPoint:(NSPoint)alignedPoint defaultPoint:(NSPoint)defaultPoint { AppKitPlaceholder(__func__); }
- (nullable id<NSAlignmentFeedbackToken>)alignmentFeedbackTokenForHorizontalMovementInView:(nullable NSView *)view previousX:(CGFloat)previousX alignedX:(CGFloat)alignedX defaultX:(CGFloat)defaultX { AppKitPlaceholder(__func__); }
- (nullable id<NSAlignmentFeedbackToken>)alignmentFeedbackTokenForVerticalMovementInView:(nullable NSView *)view previousY:(CGFloat)previousY alignedY:(CGFloat)alignedY defaultY:(CGFloat)defaultY { AppKitPlaceholder(__func__); }
- (void)performFeedback:(nonnull NSArray<id<NSAlignmentFeedbackToken>> *)alignmentFeedbackTokens performanceTime:(NSHapticFeedbackPerformanceTime)performanceTime { AppKitPlaceholder(__func__); }
@end

@implementation NSPressureConfiguration
- (nonnull instancetype)initWithPressureBehavior:(NSPressureBehavior)pressureBehavior { AppKitPlaceholder(__func__); }
- (void)set { AppKitPlaceholder(__func__); }
@end

@implementation NSButtonTouchBarItem
+ (nonnull instancetype)buttonTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier title:(nonnull NSString *)title target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)buttonTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier image:(nonnull NSImage *)image target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)buttonTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier title:(nonnull NSString *)title image:(nonnull NSImage *)image target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
@end

@implementation NSPickerTouchBarItem
+ (nonnull instancetype)pickerTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier labels:(nonnull NSArray<NSString *> *)labels selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)pickerTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier images:(nonnull NSArray<NSImage *> *)images selectionMode:(NSPickerTouchBarItemSelectionMode)selectionMode target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
- (void)setImage:(nullable NSImage *)image atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)setLabel:(nonnull NSString *)label atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (nullable NSString *)labelAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)setEnabled:(BOOL)enabled atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (BOOL)isEnabledAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
@end

@implementation NSStepperTouchBarItem
+ (nonnull instancetype)stepperTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier formatter:(nonnull NSFormatter *)formatter { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)stepperTouchBarItemWithIdentifier:(nonnull NSTouchBarItemIdentifier)identifier drawingHandler:(nonnull void (^)(NSRect, double))drawingHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSTintConfiguration
+ (NSTintConfiguration *)defaultTintConfiguration { AppKitPlaceholder(__func__); }
+ (NSTintConfiguration *)monochromeTintConfiguration { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)tintConfigurationWithPreferredColor:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)tintConfigurationWithFixedColor:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSSearchToolbarItem
- (void)beginSearchInteraction { AppKitPlaceholder(__func__); }
- (void)endSearchInteraction { AppKitPlaceholder(__func__); }
@end

@implementation NSTextRange
- (nullable instancetype)initWithLocation:(nonnull id<NSTextLocation>)location endLocation:(nullable id<NSTextLocation>)endLocation { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (BOOL)isEqualToTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (BOOL)containsLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (BOOL)containsRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (BOOL)intersectsWithTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (nullable instancetype)textRangeByIntersectingWithTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (nonnull instancetype)textRangeByFormingUnionWithTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContentManager
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)addTextLayoutManager:(nonnull NSTextLayoutManager *)textLayoutManager { AppKitPlaceholder(__func__); }
- (void)removeTextLayoutManager:(nonnull NSTextLayoutManager *)textLayoutManager { AppKitPlaceholder(__func__); }
- (void)synchronizeTextLayoutManagers:(nullable void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSTextElement *> *)textElementsForRange:(nonnull NSTextRange *)range { AppKitPlaceholder(__func__); }
- (void)performEditingTransactionUsingBlock:(nonnull void (^)(void))transaction { AppKitPlaceholder(__func__); }
- (void)recordEditActionInRange:(nonnull NSTextRange *)originalTextRange newTextRange:(nonnull NSTextRange *)newTextRange { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (NSTextRange *)documentRange { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)enumerateTextElementsFromLocation:(nullable id<NSTextLocation>)textLocation options:(NSTextContentManagerEnumerationOptions)options usingBlock:(nonnull BOOL (^)(NSTextElement * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
- (void)replaceContentsInRange:(nonnull NSTextRange *)range withTextElements:(nullable NSArray<NSTextElement *> *)textElements { AppKitPlaceholder(__func__); }
- (void)synchronizeToBackingStore:(nullable void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContentStorage
- (nullable NSAttributedString *)attributedStringForTextElement:(nonnull NSTextElement *)textElement { AppKitPlaceholder(__func__); }
- (nullable NSTextElement *)textElementForAttributedString:(nonnull NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)locationFromLocation:(nonnull id<NSTextLocation>)location withOffset:(NSInteger)offset { AppKitPlaceholder(__func__); }
- (NSInteger)offsetFromLocation:(nonnull id<NSTextLocation>)from toLocation:(nonnull id<NSTextLocation>)to { AppKitPlaceholder(__func__); }
- (nullable NSTextRange *)adjustedRangeFromRange:(nonnull NSTextRange *)textRange forEditingTextSelection:(BOOL)forEditingTextSelection { AppKitPlaceholder(__func__); }
- (NSTextStorage *)textStorage { AppKitPlaceholder(__func__); }
- (void)setTextStorage:(NSTextStorage *)value { AppKitPlaceholder(__func__); }
- (void)processEditingForTextStorage:(nonnull NSTextStorage *)textStorage edited:(NSTextStorageEditActions)editMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange { AppKitPlaceholder(__func__); }
- (void)performEditingTransactionForTextStorage:(nonnull NSTextStorage *)textStorage usingBlock:(nonnull void (^)(void))transaction { AppKitPlaceholder(__func__); }
@end

@implementation NSTextElement
- (nonnull instancetype)initWithTextContentManager:(nullable NSTextContentManager *)textContentManager { AppKitPlaceholder(__func__); }
@end

@implementation NSTextParagraph
- (nonnull instancetype)initWithAttributedString:(nullable NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
@end

@implementation NSTextListElement
- (nonnull instancetype)initWithParentElement:(nullable NSTextListElement *)parent textList:(nonnull NSTextList *)textList contents:(nullable NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey,id> *)markerAttributes childElements:(nullable NSArray<NSTextListElement *> *)children { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)textListElementWithContents:(nonnull NSAttributedString *)contents markerAttributes:(nullable NSDictionary<NSAttributedStringKey,id> *)markerAttributes textList:(nonnull NSTextList *)textList childElements:(nullable NSArray<NSTextListElement *> *)children { AppKitPlaceholder(__func__); }
+ (nullable instancetype)textListElementWithChildElements:(nonnull NSArray<NSTextListElement *> *)children textList:(nonnull NSTextList *)textList nestingLevel:(NSInteger)nestingLevel { AppKitPlaceholder(__func__); }
@end

@implementation NSTextLayoutFragment
- (nonnull instancetype)initWithTextElement:(nonnull NSTextElement *)textElement range:(nullable NSTextRange *)rangeInElement { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable NSTextLineFragment *)textLineFragmentForVerticalOffset:(CGFloat)verticalOffset requiresExactMatch:(BOOL)requiresExactMatch { AppKitPlaceholder(__func__); }
- (nullable NSTextLineFragment *)textLineFragmentForTextLocation:(nonnull id<NSTextLocation>)textLocation isUpstreamAffinity:(BOOL)isUpstreamAffinity { AppKitPlaceholder(__func__); }
- (void)invalidateLayout { AppKitPlaceholder(__func__); }
- (void)drawAtPoint:(CGPoint)point inContext:(nonnull CGContextRef)context { AppKitPlaceholder(__func__); }
- (CGRect)frameForTextAttachmentAtLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSTextLayoutManager
- (nonnull instancetype)init { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)replaceTextContentManager:(nonnull NSTextContentManager *)textContentManager { AppKitPlaceholder(__func__); }
- (void)ensureLayoutForRange:(nonnull NSTextRange *)range { AppKitPlaceholder(__func__); }
- (void)ensureLayoutForBounds:(CGRect)bounds { AppKitPlaceholder(__func__); }
- (void)invalidateLayoutForRange:(nonnull NSTextRange *)range { AppKitPlaceholder(__func__); }
- (nullable NSTextLayoutFragment *)textLayoutFragmentForPosition:(CGPoint)position { AppKitPlaceholder(__func__); }
- (nullable NSTextLayoutFragment *)textLayoutFragmentForLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)enumerateTextLayoutFragmentsFromLocation:(nullable id<NSTextLocation>)location options:(NSTextLayoutFragmentEnumerationOptions)options usingBlock:(nonnull BOOL (^)(NSTextLayoutFragment * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
- (void)enumerateRenderingAttributesFromLocation:(nonnull id<NSTextLocation>)location reverse:(BOOL)reverse usingBlock:(nonnull BOOL (^)(NSTextLayoutManager * _Nonnull __strong, NSDictionary<NSAttributedStringKey,id> * _Nonnull __strong, NSTextRange * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
- (void)setRenderingAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)renderingAttributes forTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (void)addRenderingAttribute:(nonnull NSAttributedStringKey)renderingAttribute value:(nullable id)value forTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (void)removeRenderingAttribute:(nonnull NSAttributedStringKey)renderingAttribute forTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
- (void)invalidateRenderingAttributesForTextRange:(nonnull NSTextRange *)textRange { AppKitPlaceholder(__func__); }
+ (NSDictionary<NSAttributedStringKey,id> *)linkRenderingAttributes { AppKitPlaceholder(__func__); }
- (nonnull NSDictionary<NSAttributedStringKey,id> *)renderingAttributesForLink:(nonnull id)link atLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (void)enumerateTextSegmentsInRange:(nonnull NSTextRange *)textRange type:(NSTextLayoutManagerSegmentType)type options:(NSTextLayoutManagerSegmentOptions)options usingBlock:(nonnull BOOL (^)(NSTextRange * _Nullable __strong, CGRect, CGFloat, NSTextContainer * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
- (void)replaceContentsInRange:(nonnull NSTextRange *)range withTextElements:(nonnull NSArray<NSTextElement *> *)textElements { AppKitPlaceholder(__func__); }
- (void)replaceContentsInRange:(nonnull NSTextRange *)range withAttributedString:(nonnull NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (NSTextRange *)documentRange { AppKitPlaceholder(__func__); }
- (void)enumerateSubstringsFromLocation:(nonnull id<NSTextLocation>)location options:(NSStringEnumerationOptions)options usingBlock:(nonnull void (^)(NSString * _Nullable __strong, NSTextRange * _Nonnull __strong, NSTextRange * _Nullable __strong, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (nullable NSTextRange *)textRangeForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (nullable id<NSTextLocation>)locationFromLocation:(nonnull id<NSTextLocation>)location withOffset:(NSInteger)offset { AppKitPlaceholder(__func__); }
- (NSInteger)offsetFromLocation:(nonnull id<NSTextLocation>)from toLocation:(nonnull id<NSTextLocation>)to { AppKitPlaceholder(__func__); }
- (NSTextSelectionNavigationWritingDirection)baseWritingDirectionAtLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
- (void)enumerateCaretOffsetsInLineFragmentAtLocation:(nonnull id<NSTextLocation>)location usingBlock:(nonnull void (^)(CGFloat, id<NSTextLocation> _Nonnull __strong, BOOL, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (nullable NSTextRange *)lineFragmentRangeForPoint:(CGPoint)point inContainerAtLocation:(nonnull id<NSTextLocation>)location { AppKitPlaceholder(__func__); }
@end

@implementation NSTextLineFragment
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)attributedString range:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithString:(nonnull NSString *)string attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)drawAtPoint:(CGPoint)point inContext:(nonnull CGContextRef)context { AppKitPlaceholder(__func__); }
- (CGPoint)locationForCharacterAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)characterIndexForPoint:(CGPoint)point { AppKitPlaceholder(__func__); }
- (CGFloat)fractionOfDistanceThroughGlyphForPoint:(CGPoint)point { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSAdaptiveImageGlyph
- (nonnull instancetype)initWithImageContent:(nonnull NSData *)imageContent { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (UTType *)contentType { AppKitPlaceholder(__func__); }
- (CGImageRef _Nullable)imageForProposedSize:(CGSize)proposedSize scaleFactor:(CGFloat)scaleFactor imageOffset:(out CGPoint * _Nonnull)outImageOffset imageSize:(out CGSize * _Nonnull)outImageSize { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSWritingToolsCoordinatorAnimationParameters
@end

@implementation NSWritingToolsCoordinatorContext
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)attributedString range:(NSRange)range { AppKitPlaceholder(__func__); }
@end

@implementation NSWritingToolsCoordinator
+ (BOOL)isWritingToolsAvailable { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithDelegate:(nullable id<NSWritingToolsCoordinatorDelegate>)delegate { AppKitPlaceholder(__func__); }
- (void)stopWritingTools { AppKitPlaceholder(__func__); }
- (void)updateRange:(NSRange)range withText:(nonnull NSAttributedString *)replacementText reason:(NSWritingToolsCoordinatorTextUpdateReason)reason forContextWithIdentifier:(nonnull NSUUID *)contextID __attribute__((swift_name("updateRange(_:with:reason:forContextWithIdentifier:)"))) { AppKitPlaceholder(__func__); }
- (void)updateForReflowedTextInContextWithIdentifier:(nonnull NSUUID *)contextID __attribute__((swift_name("updateForReflowedTextInContextWithIdentifier(_:)"))) { AppKitPlaceholder(__func__); }
- (nullable NSUUID *)startTextAnimation:(NSWritingToolsCoordinatorTextAnimation)textAnimation forRange:(NSRange)range inContext:(nonnull NSWritingToolsCoordinatorContext *)context writingDirection:(NSWritingDirection)writingDirection __attribute__((swift_name("startTextAnimation(_:for:in:writingDirection:)"))) { AppKitPlaceholder(__func__); }
- (void)cancelTextAnimationsWithIdentifiers:(nonnull NSArray<NSUUID *> *)identifiers __attribute__((swift_name("cancelTextAnimations(identifiers:)"))) { AppKitPlaceholder(__func__); }
- (BOOL)showGrammarPresentationForRange:(NSRange)range inContext:(nonnull NSWritingToolsCoordinatorContext *)context { AppKitPlaceholder(__func__); }
@end

@implementation NSTextPreview
- (nonnull instancetype)initWithSnapshotImage:(nonnull CGImageRef)snapshotImage presentationFrame:(NSRect)presentationFrame candidateRects:(nonnull NSArray<NSValue *> *)candidateRects { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithSnapshotImage:(nonnull CGImageRef)snapshotImage presentationFrame:(NSRect)presentationFrame { AppKitPlaceholder(__func__); }
@end

@implementation NSNibConnector
- (void)replaceObject:(nonnull id)oldObject withObject:(nonnull id)newObject { AppKitPlaceholder(__func__); }
- (void)establishConnection { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
@end

@implementation NSNibControlConnector
- (void)establishConnection { AppKitPlaceholder(__func__); }
@end

@implementation NSNibOutletConnector
- (void)establishConnection { AppKitPlaceholder(__func__); }
@end

@implementation CIColor (AppKitPlaceholders)
- (nullable instancetype)initWithColor:(nonnull NSColor *)color { AppKitPlaceholder(__func__); }
@end

@implementation CIImage (AppKitPlaceholders)
- (nullable instancetype)initWithBitmapImageRep:(nonnull NSBitmapImageRep *)bitmapImageRep { AppKitPlaceholder(__func__); }
- (void)drawInRect:(NSRect)rect fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta { AppKitPlaceholder(__func__); }
- (void)drawAtPoint:(NSPoint)point fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta { AppKitPlaceholder(__func__); }
@end

@implementation NSATSTypesetter (AppKitPlaceholders)
- (NSRect)lineFragmentRectForProposedRect:(NSRect)proposedRect remainingRect:(null_unspecified NSRectPointer)remainingRect { AppKitPlaceholder(__func__); }
- (BOOL)usesFontLeading { AppKitPlaceholder(__func__); }
- (void)setUsesFontLeading:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSTypesetterBehavior)typesetterBehavior { AppKitPlaceholder(__func__); }
- (void)setTypesetterBehavior:(NSTypesetterBehavior)value { AppKitPlaceholder(__func__); }
- (float)hyphenationFactor { AppKitPlaceholder(__func__); }
- (void)setHyphenationFactor:(float)value { AppKitPlaceholder(__func__); }
- (CGFloat)lineFragmentPadding { AppKitPlaceholder(__func__); }
- (void)setLineFragmentPadding:(CGFloat)value { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)substituteFontForFont:(nonnull NSFont *)originalFont { AppKitPlaceholder(__func__); }
- (nullable NSTextTab *)textTabForGlyphLocation:(CGFloat)glyphLocation writingDirection:(NSWritingDirection)direction maxLocation:(CGFloat)maxLocation { AppKitPlaceholder(__func__); }
- (BOOL)bidiProcessingEnabled { AppKitPlaceholder(__func__); }
- (void)setBidiProcessingEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedString { AppKitPlaceholder(__func__); }
- (void)setAttributedString:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (void)setParagraphGlyphRange:(NSRange)paragraphRange separatorGlyphRange:(NSRange)paragraphSeparatorRange { AppKitPlaceholder(__func__); }
- (NSRange)paragraphGlyphRange { AppKitPlaceholder(__func__); }
- (NSRange)paragraphSeparatorGlyphRange { AppKitPlaceholder(__func__); }
- (NSUInteger)layoutParagraphAtPoint:(nonnull NSPoint *)lineFragmentOrigin { AppKitPlaceholder(__func__); }
- (CGFloat)lineSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (CGFloat)paragraphSpacingBeforeGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (CGFloat)paragraphSpacingAfterGlyphAtIndex:(NSUInteger)glyphIndex withProposedLineFragmentRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSLayoutManager *)layoutManager { AppKitPlaceholder(__func__); }
- (NSTextContainer *)currentTextContainer { AppKitPlaceholder(__func__); }
- (void)setHardInvalidation:(BOOL)flag forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)getLineFragmentRect:(nonnull NSRect *)lineFragmentRect usedRect:(nonnull NSRect *)lineFragmentUsedRect forParagraphSeparatorGlyphRange:(NSRange)paragraphSeparatorGlyphRange atProposedOrigin:(NSPoint)lineOrigin { AppKitPlaceholder(__func__); }
- (void)willSetLineFragmentRect:(nonnull NSRect *)lineRect forGlyphRange:(NSRange)glyphRange usedRect:(nonnull NSRect *)usedRect baselineOffset:(nonnull CGFloat *)baselineOffset { AppKitPlaceholder(__func__); }
- (BOOL)shouldBreakLineByWordBeforeCharacterAtIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (BOOL)shouldBreakLineByHyphenatingBeforeCharacterAtIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (float)hyphenationFactorForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (UTF32Char)hyphenCharacterForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSRect)boundingBoxForControlGlyphAtIndex:(NSUInteger)glyphIndex forTextContainer:(nonnull NSTextContainer *)textContainer proposedLineFragment:(NSRect)proposedRect glyphPosition:(NSPoint)glyphPosition characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)getGlyphsInRange:(NSRange)glyphsRange glyphs:(null_unspecified NSGlyph *)glyphBuffer characterIndexes:(null_unspecified NSUInteger *)charIndexBuffer glyphInscriptions:(null_unspecified NSGlyphInscription *)inscribeBuffer elasticBits:(null_unspecified BOOL *)elasticBuffer { AppKitPlaceholder(__func__); }
@end

@implementation NSActionCell (AppKitPlaceholders)
@end

@implementation NSAffineTransform (AppKitPlaceholders)
- (nonnull NSBezierPath *)transformBezierPath:(nonnull NSBezierPath *)path { AppKitPlaceholder(__func__); }
- (void)set { AppKitPlaceholder(__func__); }
- (void)concat { AppKitPlaceholder(__func__); }
@end

@implementation NSAlert (AppKitPlaceholders)
+ (nonnull NSAlert *)alertWithMessageText:(nullable NSString *)message defaultButton:(nullable NSString *)defaultButton alternateButton:(nullable NSString *)alternateButton otherButton:(nullable NSString *)otherButton informativeTextWithFormat:(nonnull NSString *)format, ... { AppKitPlaceholder(__func__); }
- (void)beginSheetModalForWindow:(nonnull NSWindow *)window modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
@end

@implementation NSAppleScript (AppKitPlaceholders)
- (NSAttributedString *)richTextSource { AppKitPlaceholder(__func__); }
@end

@implementation NSApplication (AppKitPlaceholders)
- (BOOL)applicationShouldSuppressHighDynamicRangeContent { AppKitPlaceholder(__func__); }
- (void)yieldActivationToApplication:(nonnull NSRunningApplication *)application __attribute__((swift_name("yieldActivation(to:)"))) { AppKitPlaceholder(__func__); }
- (void)yieldActivationToApplicationWithBundleIdentifier:(nonnull NSString *)bundleIdentifier __attribute__((swift_name("yieldActivation(toApplicationWithBundleIdentifier:)"))) { AppKitPlaceholder(__func__); }
- (void)hideOtherApplications:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)unhideAllApplications:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSModalResponse)runModalForWindow:(nonnull NSWindow *)window { AppKitPlaceholder(__func__); }
- (void)stopModal { AppKitPlaceholder(__func__); }
- (void)stopModalWithCode:(NSModalResponse)returnCode { AppKitPlaceholder(__func__); }
- (void)abortModal { AppKitPlaceholder(__func__); }
- (NSWindow *)modalWindow { AppKitPlaceholder(__func__); }
- (nonnull NSModalSession)beginModalSessionForWindow:(nonnull NSWindow *)window { AppKitPlaceholder(__func__); }
- (NSModalResponse)runModalSession:(nonnull NSModalSession)session { AppKitPlaceholder(__func__); }
- (void)endModalSession:(nonnull NSModalSession)session { AppKitPlaceholder(__func__); }
- (NSInteger)requestUserAttention:(NSRequestUserAttentionType)requestType { AppKitPlaceholder(__func__); }
- (void)cancelUserAttentionRequest:(NSInteger)request { AppKitPlaceholder(__func__); }
- (void)enumerateWindowsWithOptions:(NSWindowListOptions)options usingBlock:(nonnull void (^)(NSWindow * _Nonnull __strong, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
- (void)preventWindowOrdering { AppKitPlaceholder(__func__); }
- (NSImage *)applicationIconImage { AppKitPlaceholder(__func__); }
- (void)setApplicationIconImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSDockTile *)dockTile { AppKitPlaceholder(__func__); }
- (void)reportException:(nonnull NSException *)exception { AppKitPlaceholder(__func__); }
+ (void)detachDrawingThread:(nonnull SEL)selector toTarget:(nonnull id)target withObject:(nullable id)argument { AppKitPlaceholder(__func__); }
- (void)replyToOpenOrPrint:(NSApplicationDelegateReply)reply { AppKitPlaceholder(__func__); }
- (void)orderFrontCharacterPalette:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSApplicationPresentationOptions)presentationOptions { AppKitPlaceholder(__func__); }
- (void)setPresentationOptions:(NSApplicationPresentationOptions)value { AppKitPlaceholder(__func__); }
- (NSApplicationPresentationOptions)currentSystemPresentationOptions { AppKitPlaceholder(__func__); }
- (NSApplicationOcclusionState)occlusionState { AppKitPlaceholder(__func__); }
- (BOOL)isProtectedDataAvailable { AppKitPlaceholder(__func__); }
- (void)arrangeInFront:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)removeWindowsItem:(nonnull NSWindow *)win { AppKitPlaceholder(__func__); }
- (void)addWindowsItem:(nonnull NSWindow *)win title:(nonnull NSString *)string filename:(BOOL)isFilename { AppKitPlaceholder(__func__); }
- (void)changeWindowsItem:(nonnull NSWindow *)win title:(nonnull NSString *)string filename:(BOOL)isFilename { AppKitPlaceholder(__func__); }
- (void)updateWindowsItem:(nonnull NSWindow *)win { AppKitPlaceholder(__func__); }
- (void)miniaturizeAll:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isFullKeyboardAccessEnabled { AppKitPlaceholder(__func__); }
- (NSMenu *)servicesMenu { AppKitPlaceholder(__func__); }
- (void)setServicesMenu:(NSMenu *)value { AppKitPlaceholder(__func__); }
- (void)registerServicesMenuSendTypes:(nonnull NSArray<NSPasteboardType> *)sendTypes returnTypes:(nonnull NSArray<NSPasteboardType> *)returnTypes { AppKitPlaceholder(__func__); }
- (id)servicesProvider { AppKitPlaceholder(__func__); }
- (void)setServicesProvider:(id)value { AppKitPlaceholder(__func__); }
- (void)orderFrontStandardAboutPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontStandardAboutPanelWithOptions:(nonnull NSDictionary<NSAboutPanelOptionKey,id> *)optionsDictionary { AppKitPlaceholder(__func__); }
- (NSUserInterfaceLayoutDirection)userInterfaceLayoutDirection { AppKitPlaceholder(__func__); }
- (void)disableRelaunchOnLogin { AppKitPlaceholder(__func__); }
- (void)enableRelaunchOnLogin { AppKitPlaceholder(__func__); }
- (void)registerForRemoteNotifications { AppKitPlaceholder(__func__); }
- (void)unregisterForRemoteNotifications { AppKitPlaceholder(__func__); }
- (BOOL)isRegisteredForRemoteNotifications { AppKitPlaceholder(__func__); }
- (void)registerForRemoteNotificationTypes:(NSRemoteNotificationType)types { AppKitPlaceholder(__func__); }
- (NSRemoteNotificationType)enabledRemoteNotificationTypes { AppKitPlaceholder(__func__); }
- (NSInteger)runModalForWindow:(null_unspecified NSWindow *)window relativeToWindow:(null_unspecified NSWindow *)docWindow { AppKitPlaceholder(__func__); }
- (nonnull NSModalSession)beginModalSessionForWindow:(null_unspecified NSWindow *)window relativeToWindow:(null_unspecified NSWindow *)docWindow { AppKitPlaceholder(__func__); }
- (void)application:(null_unspecified NSApplication *)sender printFiles:(null_unspecified NSArray<NSString *> *)filenames { AppKitPlaceholder(__func__); }
- (void)beginSheet:(nonnull NSWindow *)sheet modalForWindow:(nonnull NSWindow *)docWindow modalDelegate:(nullable id)modalDelegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(null_unspecified void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)endSheet:(nonnull NSWindow *)sheet { AppKitPlaceholder(__func__); }
- (void)endSheet:(nonnull NSWindow *)sheet returnCode:(NSInteger)returnCode { AppKitPlaceholder(__func__); }
- (nullable NSWindow *)makeWindowsPerform:(nonnull SEL)selector inOrder:(BOOL)inOrder { AppKitPlaceholder(__func__); }
- (NSGraphicsContext *)context { AppKitPlaceholder(__func__); }
- (void)activateContextHelpMode:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)showHelp:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticCustomizeTouchBarMenuItemEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticCustomizeTouchBarMenuItemEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleTouchBarCustomizationPalette:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontColorPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)runPageLayout:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSArray<NSDocument *> *)orderedDocuments { AppKitPlaceholder(__func__); }
- (NSArray<NSWindow *> *)orderedWindows { AppKitPlaceholder(__func__); }
- (void)registerUserInterfaceItemSearchHandler:(nonnull id<NSUserInterfaceItemSearching>)handler { AppKitPlaceholder(__func__); }
- (void)unregisterUserInterfaceItemSearchHandler:(nonnull id<NSUserInterfaceItemSearching>)handler { AppKitPlaceholder(__func__); }
- (BOOL)searchString:(nonnull NSString *)searchString inUserInterfaceItemString:(nonnull NSString *)stringToSearch searchRange:(NSRange)searchRange foundRange:(nullable NSRange *)foundRange { AppKitPlaceholder(__func__); }
- (BOOL)restoreWindowWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier state:(nonnull NSCoder *)state completionHandler:(nonnull void (^)(NSWindow * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)extendStateRestoration { AppKitPlaceholder(__func__); }
- (void)completeStateRestoration { AppKitPlaceholder(__func__); }
@end

@implementation NSAttributedString (AppKitPlaceholders)
- (nullable instancetype)initWithURL:(nonnull NSURL *)url options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nullable NSData *)dataFromRange:(NSRange)range documentAttributes:(nonnull NSDictionary<NSAttributedStringDocumentAttributeKey,id> *)dict error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nullable NSFileWrapper *)fileWrapperFromRange:(NSRange)range documentAttributes:(nonnull NSDictionary<NSAttributedStringDocumentAttributeKey,id> *)dict error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (BOOL)containsAttachmentsInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (BOOL)prefersRTFDInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithRTF:(nonnull NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithRTFD:(nonnull NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithHTML:(nonnull NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithHTML:(nonnull NSData *)data baseURL:(nonnull NSURL *)base documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithDocFormat:(nonnull NSData *)data documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithHTML:(nonnull NSData *)data options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)options documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithRTFDFileWrapper:(nonnull NSFileWrapper *)wrapper documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable NSData *)RTFFromRange:(NSRange)range documentAttributes:(nonnull NSDictionary<NSAttributedStringDocumentAttributeKey,id> *)dict { AppKitPlaceholder(__func__); }
- (nullable NSData *)RTFDFromRange:(NSRange)range documentAttributes:(nonnull NSDictionary<NSAttributedStringDocumentAttributeKey,id> *)dict { AppKitPlaceholder(__func__); }
- (nullable NSFileWrapper *)RTFDFileWrapperFromRange:(NSRange)range documentAttributes:(nonnull NSDictionary<NSAttributedStringDocumentAttributeKey,id> *)dict { AppKitPlaceholder(__func__); }
- (nullable NSData *)docFormatFromRange:(NSRange)range documentAttributes:(nonnull NSDictionary<NSAttributedStringDocumentAttributeKey,id> *)dict { AppKitPlaceholder(__func__); }
- (nonnull NSDictionary<NSAttributedStringKey,id> *)fontAttributesInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nonnull NSDictionary<NSAttributedStringKey,id> *)rulerAttributesInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSUInteger)lineBreakBeforeIndex:(NSUInteger)location withinRange:(NSRange)aRange { AppKitPlaceholder(__func__); }
- (NSUInteger)lineBreakByHyphenatingBeforeIndex:(NSUInteger)location withinRange:(NSRange)aRange { AppKitPlaceholder(__func__); }
- (NSRange)doubleClickAtIndex:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSUInteger)nextWordFromIndex:(NSUInteger)location forward:(BOOL)isForward { AppKitPlaceholder(__func__); }
- (NSRange)rangeOfTextBlock:(nonnull NSTextBlock *)block atIndex:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSRange)rangeOfTextTable:(nonnull NSTextTable *)table atIndex:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSRange)rangeOfTextList:(nonnull NSTextList *)list atIndex:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSInteger)itemNumberInTextList:(nonnull NSTextList *)list atIndex:(NSUInteger)location { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)textTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)textUnfilteredTypes { AppKitPlaceholder(__func__); }
- (BOOL)containsAttachments { AppKitPlaceholder(__func__); }
+ (nonnull NSArray *)textFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray *)textPasteboardTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray *)textUnfilteredFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray *)textUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)url documentAttributes:(NSDictionary * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithPath:(nonnull NSString *)path documentAttributes:(NSDictionary * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (nullable NSURL *)URLAtIndex:(NSUInteger)location effectiveRange:(nonnull NSRangePointer)effectiveRange { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)attributedStringWithAttachment:(nonnull NSTextAttachment *)attachment attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes { AppKitPlaceholder(__func__); }
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context { AppKitPlaceholder(__func__); }
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options context:(nullable NSStringDrawingContext *)context { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)attributedStringWithAdaptiveImageGlyph:(nonnull NSAdaptiveImageGlyph *)adaptiveImageGlyph attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes { AppKitPlaceholder(__func__); }
@end

@implementation NSBezierPath (AppKitPlaceholders)
+ (nonnull NSBezierPath *)bezierPathWithCGPath:(nonnull CGPathRef)cgPath { AppKitPlaceholder(__func__); }
+ (void)drawPackedGlyphs:(nonnull const char *)packedGlyphs atPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (void)relativeCurveToPoint:(NSPoint)endPoint controlPoint:(NSPoint)controlPoint { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithCGGlyph:(CGGlyph)glyph inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithCGGlyphs:(nonnull const CGGlyph *)glyphs count:(NSInteger)count inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (BOOL)cachesBezierPath { AppKitPlaceholder(__func__); }
- (void)setCachesBezierPath:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithGlyph:(NSGlyph)glyph inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithGlyphs:(nonnull NSGlyph *)glyphs count:(NSInteger)count inFont:(nonnull NSFont *)font { AppKitPlaceholder(__func__); }
- (void)appendBezierPathWithPackedGlyphs:(nonnull const char *)packedGlyphs { AppKitPlaceholder(__func__); }
@end

@implementation NSBitmapImageRep (AppKitPlaceholders)
- (nullable instancetype)initWithFocusedViewRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)ciImage { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSImageRep *> *)imageRepsWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
+ (nullable instancetype)imageRepWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
- (void)getCompression:(nullable NSTIFFCompression *)compression factor:(nullable float *)factor { AppKitPlaceholder(__func__); }
- (void)setCompression:(NSTIFFCompression)compression factor:(float)factor { AppKitPlaceholder(__func__); }
- (NSData *)TIFFRepresentation { AppKitPlaceholder(__func__); }
- (nullable NSData *)TIFFRepresentationUsingCompression:(NSTIFFCompression)comp factor:(float)factor { AppKitPlaceholder(__func__); }
+ (nullable NSData *)TIFFRepresentationOfImageRepsInArray:(nonnull NSArray<NSImageRep *> *)array { AppKitPlaceholder(__func__); }
+ (nullable NSData *)TIFFRepresentationOfImageRepsInArray:(nonnull NSArray<NSImageRep *> *)array usingCompression:(NSTIFFCompression)comp factor:(float)factor { AppKitPlaceholder(__func__); }
+ (void)getTIFFCompressionTypes:(const NSTIFFCompression * _Nullable * _Nonnull)list count:(nonnull NSInteger *)numTypes { AppKitPlaceholder(__func__); }
+ (nullable NSString *)localizedNameForTIFFCompressionType:(NSTIFFCompression)compression { AppKitPlaceholder(__func__); }
- (BOOL)canBeCompressedUsing:(NSTIFFCompression)compression { AppKitPlaceholder(__func__); }
- (void)colorizeByMappingGray:(CGFloat)midPoint toColor:(nullable NSColor *)midPointColor blackMapping:(nullable NSColor *)shadowColor whiteMapping:(nullable NSColor *)lightColor { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initForIncrementalLoad { AppKitPlaceholder(__func__); }
- (NSInteger)incrementalLoadFromData:(nonnull NSData *)data complete:(BOOL)complete { AppKitPlaceholder(__func__); }
- (NSColorSpace *)colorSpace { AppKitPlaceholder(__func__); }
- (nullable NSBitmapImageRep *)bitmapImageRepByConvertingToColorSpace:(nonnull NSColorSpace *)targetSpace renderingIntent:(NSColorRenderingIntent)renderingIntent { AppKitPlaceholder(__func__); }
- (nullable NSBitmapImageRep *)bitmapImageRepByRetaggingWithColorSpace:(nonnull NSColorSpace *)newSpace { AppKitPlaceholder(__func__); }
+ (nullable NSData *)representationOfImageRepsInArray:(nonnull NSArray<NSImageRep *> *)imageReps usingType:(NSBitmapImageFileType)storageType properties:(nonnull NSDictionary<NSBitmapImageRepPropertyKey,id> *)properties { AppKitPlaceholder(__func__); }
- (nullable NSData *)representationUsingType:(NSBitmapImageFileType)storageType properties:(nonnull NSDictionary<NSBitmapImageRepPropertyKey,id> *)properties { AppKitPlaceholder(__func__); }
- (void)setProperty:(nonnull NSBitmapImageRepPropertyKey)property withValue:(nullable id)value { AppKitPlaceholder(__func__); }
- (nullable id)valueForProperty:(nonnull NSBitmapImageRepPropertyKey)property { AppKitPlaceholder(__func__); }
@end

@implementation NSBox (AppKitPlaceholders)
- (NSBorderType)borderType { AppKitPlaceholder(__func__); }
- (void)setBorderType:(NSBorderType)value { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
@end

@implementation NSBrowser (AppKitPlaceholders)
- (void)setAcceptsArrowKeys:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)acceptsArrowKeys { AppKitPlaceholder(__func__); }
- (void)displayColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
- (void)displayAllColumns { AppKitPlaceholder(__func__); }
- (void)scrollViaScroller:(null_unspecified NSScroller *)sender { AppKitPlaceholder(__func__); }
- (void)updateScroller { AppKitPlaceholder(__func__); }
- (void)setMatrixClass:(nonnull Class)factoryId { AppKitPlaceholder(__func__); }
- (nonnull Class)matrixClass { AppKitPlaceholder(__func__); }
- (NSInteger)columnOfMatrix:(nonnull NSMatrix *)matrix { AppKitPlaceholder(__func__); }
- (nullable NSMatrix *)matrixInColumn:(NSInteger)column { AppKitPlaceholder(__func__); }
@end

@implementation NSBundle (AppKitPlaceholders)
- (nullable NSAttributedString *)contextHelpForKey:(nonnull NSHelpManagerContextHelpKey)key { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForResource:(nonnull NSImageName)name { AppKitPlaceholder(__func__); }
- (nullable NSString *)pathForImageResource:(nonnull NSImageName)name { AppKitPlaceholder(__func__); }
- (nullable NSURL *)URLForImageResource:(nonnull NSImageName)name { AppKitPlaceholder(__func__); }
- (BOOL)loadNibNamed:(nonnull NSNibName)nibName owner:(nullable id)owner topLevelObjects:(NSArray * _Nullable __autoreleasing * _Nullable)topLevelObjects { AppKitPlaceholder(__func__); }
+ (BOOL)loadNibFile:(null_unspecified NSString *)fileName externalNameTable:(null_unspecified NSDictionary *)context withZone:(null_unspecified NSZone *)zone { AppKitPlaceholder(__func__); }
+ (BOOL)loadNibNamed:(null_unspecified NSString *)nibName owner:(null_unspecified id)owner { AppKitPlaceholder(__func__); }
- (BOOL)loadNibFile:(null_unspecified NSString *)fileName externalNameTable:(null_unspecified NSDictionary *)context withZone:(null_unspecified NSZone *)zone { AppKitPlaceholder(__func__); }
- (nullable NSString *)pathForSoundResource:(nonnull NSSoundName)name { AppKitPlaceholder(__func__); }
@end

@implementation NSButton (AppKitPlaceholders)
- (NSAttributedString *)attributedTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedAlternateTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedAlternateTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (BOOL)hasDestructiveAction { AppKitPlaceholder(__func__); }
- (void)setHasDestructiveAction:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSSound *)sound { AppKitPlaceholder(__func__); }
- (void)setSound:(NSSound *)value { AppKitPlaceholder(__func__); }
- (BOOL)isSpringLoaded { AppKitPlaceholder(__func__); }
- (void)setSpringLoaded:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSInteger)maxAcceleratorLevel { AppKitPlaceholder(__func__); }
- (void)setMaxAcceleratorLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (void)setPeriodicDelay:(float)delay interval:(float)interval { AppKitPlaceholder(__func__); }
- (void)getPeriodicDelay:(nonnull float *)delay interval:(nonnull float *)interval { AppKitPlaceholder(__func__); }
- (NSColor *)contentTintColor { AppKitPlaceholder(__func__); }
- (void)setContentTintColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (NSTintProminence)tintProminence { AppKitPlaceholder(__func__); }
- (void)setTintProminence:(NSTintProminence)value { AppKitPlaceholder(__func__); }
- (BOOL)imageHugsTitle { AppKitPlaceholder(__func__); }
- (void)setImageHugsTitle:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSImageSymbolConfiguration *)symbolConfiguration { AppKitPlaceholder(__func__); }
- (void)setSymbolConfiguration:(NSImageSymbolConfiguration *)value { AppKitPlaceholder(__func__); }
- (void)compressWithPrioritizedCompressionOptions:(nonnull NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions { AppKitPlaceholder(__func__); }
- (NSSize)minimumSizeWithPrioritizedCompressionOptions:(nonnull NSArray<NSUserInterfaceCompressionOptions *> *)prioritizedOptions { AppKitPlaceholder(__func__); }
- (NSUserInterfaceCompressionOptions *)activeCompressionOptions { AppKitPlaceholder(__func__); }
- (NSControlBorderShape)borderShape { AppKitPlaceholder(__func__); }
- (void)setBorderShape:(NSControlBorderShape)value { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
@end

@implementation NSButtonCell (AppKitPlaceholders)
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedAlternateTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedAlternateTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isOpaque { AppKitPlaceholder(__func__); }
- (BOOL)imageDimsWhenDisabled { AppKitPlaceholder(__func__); }
- (void)setImageDimsWhenDisabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSSound *)sound { AppKitPlaceholder(__func__); }
- (void)setSound:(NSSound *)value { AppKitPlaceholder(__func__); }
- (NSColor *)backgroundColor { AppKitPlaceholder(__func__); }
- (void)setBackgroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (void)setPeriodicDelay:(float)delay interval:(float)interval { AppKitPlaceholder(__func__); }
- (void)getPeriodicDelay:(nonnull float *)delay interval:(nonnull float *)interval { AppKitPlaceholder(__func__); }
- (void)performClick:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)mouseEntered:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)mouseExited:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)drawBezelWithFrame:(NSRect)frame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawImage:(nonnull NSImage *)image withFrame:(NSRect)frame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (NSRect)drawTitle:(nonnull NSAttributedString *)title withFrame:(NSRect)frame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (NSGradientType)gradientType { AppKitPlaceholder(__func__); }
- (void)setGradientType:(NSGradientType)value { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
- (void)setAlternateTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
- (void)setAlternateMnemonicLocation:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSUInteger)alternateMnemonicLocation { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)alternateMnemonic { AppKitPlaceholder(__func__); }
- (NSFont *)keyEquivalentFont { AppKitPlaceholder(__func__); }
- (void)setKeyEquivalentFont:(NSFont *)value { AppKitPlaceholder(__func__); }
- (void)setKeyEquivalentFont:(nonnull NSString *)fontName size:(CGFloat)fontSize { AppKitPlaceholder(__func__); }
@end

@implementation NSCell (AppKitPlaceholders)
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)prefersTrackingUntilMouseUp { AppKitPlaceholder(__func__); }
- (BOOL)isOpaque { AppKitPlaceholder(__func__); }
- (void)takeIntValueFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)takeFloatValueFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)takeDoubleValueFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)takeStringValueFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)takeObjectValueFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)takeIntegerValueFrom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSInteger)cellAttribute:(NSCellAttribute)parameter { AppKitPlaceholder(__func__); }
- (void)setCellAttribute:(NSCellAttribute)parameter to:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRect)imageRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)titleRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)drawingRectForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
+ (nonnull NSString *)_bulletStringForString:(nonnull NSString *)string bulletCharacter:(unichar)bulletChar { AppKitPlaceholder(__func__); }
- (NSSize)cellSize { AppKitPlaceholder(__func__); }
- (NSSize)cellSizeForBounds:(NSRect)rect { AppKitPlaceholder(__func__); }
- (nullable NSColor *)highlightColorWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)calcDrawInfo:(NSRect)rect { AppKitPlaceholder(__func__); }
- (nonnull NSText *)setUpFieldEditorAttributes:(nonnull NSText *)textObj { AppKitPlaceholder(__func__); }
- (void)drawInteriorWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)drawWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (void)highlight:(BOOL)flag withFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (NSInteger)mouseDownFlags { AppKitPlaceholder(__func__); }
- (void)getPeriodicDelay:(nonnull float *)delay interval:(nonnull float *)interval { AppKitPlaceholder(__func__); }
- (BOOL)trackMouse:(nonnull NSEvent *)event inRect:(NSRect)cellFrame ofView:(nonnull NSView *)controlView untilMouseUp:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)editWithFrame:(NSRect)rect inView:(nonnull NSView *)controlView editor:(nonnull NSText *)textObj delegate:(nullable id)delegate event:(nullable NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)selectWithFrame:(NSRect)rect inView:(nonnull NSView *)controlView editor:(nonnull NSText *)textObj delegate:(nullable id)delegate start:(NSInteger)selStart length:(NSInteger)selLength { AppKitPlaceholder(__func__); }
- (void)endEditing:(nonnull NSText *)textObj { AppKitPlaceholder(__func__); }
- (void)resetCursorRect:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (NSMenu *)menu { AppKitPlaceholder(__func__); }
- (void)setMenu:(NSMenu *)value { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)menuForEvent:(nonnull NSEvent *)event inRect:(NSRect)cellFrame ofView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
+ (NSMenu *)defaultMenu { AppKitPlaceholder(__func__); }
- (NSWritingDirection)baseWritingDirection { AppKitPlaceholder(__func__); }
- (void)setBaseWritingDirection:(NSWritingDirection)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsUndo { AppKitPlaceholder(__func__); }
- (void)setAllowsUndo:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)truncatesLastVisibleLine { AppKitPlaceholder(__func__); }
- (void)setTruncatesLastVisibleLine:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSUserInterfaceLayoutDirection)userInterfaceLayoutDirection { AppKitPlaceholder(__func__); }
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)value { AppKitPlaceholder(__func__); }
- (nullable NSTextView *)fieldEditorForView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (BOOL)usesSingleLineMode { AppKitPlaceholder(__func__); }
- (void)setUsesSingleLineMode:(BOOL)value { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSDraggingImageComponent *> *)draggingImageComponentsWithFrame:(NSRect)frame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (BOOL)acceptsFirstResponder { AppKitPlaceholder(__func__); }
- (BOOL)showsFirstResponder { AppKitPlaceholder(__func__); }
- (void)setShowsFirstResponder:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)performClick:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSFocusRingType)focusRingType { AppKitPlaceholder(__func__); }
- (void)setFocusRingType:(NSFocusRingType)value { AppKitPlaceholder(__func__); }
+ (NSFocusRingType)defaultFocusRingType { AppKitPlaceholder(__func__); }
- (void)drawFocusRingMaskWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (NSRect)focusRingMaskBoundsForFrame:(NSRect)cellFrame inView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (BOOL)wantsNotificationForMarkedText { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedStringValue { AppKitPlaceholder(__func__); }
- (void)setAttributedStringValue:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsEditingTextAttributes { AppKitPlaceholder(__func__); }
- (void)setAllowsEditingTextAttributes:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)importsGraphics { AppKitPlaceholder(__func__); }
- (void)setImportsGraphics:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSCellHitResult)hitTestForEvent:(nonnull NSEvent *)event inRect:(NSRect)cellFrame ofView:(nonnull NSView *)controlView { AppKitPlaceholder(__func__); }
- (NSRect)expansionFrameWithFrame:(NSRect)cellFrame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)drawWithExpansionFrame:(NSRect)cellFrame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (NSBackgroundStyle)interiorBackgroundStyle { AppKitPlaceholder(__func__); }
- (NSControlTint)controlTint { AppKitPlaceholder(__func__); }
- (void)setControlTint:(NSControlTint)value { AppKitPlaceholder(__func__); }
- (NSInteger)entryType { AppKitPlaceholder(__func__); }
- (void)setEntryType:(NSInteger)type { AppKitPlaceholder(__func__); }
- (BOOL)isEntryAcceptable:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (void)setFloatingPointFormat:(BOOL)autoRange left:(NSUInteger)leftDigits right:(NSUInteger)rightDigits { AppKitPlaceholder(__func__); }
- (void)setMnemonicLocation:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSUInteger)mnemonicLocation { AppKitPlaceholder(__func__); }
- (nonnull NSString *)mnemonic { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(nonnull NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
@end

@implementation NSClipView (AppKitPlaceholders)
- (NSPoint)constrainScrollPoint:(NSPoint)newOrigin { AppKitPlaceholder(__func__); }
- (BOOL)copiesOnScroll { AppKitPlaceholder(__func__); }
- (void)setCopiesOnScroll:(BOOL)value { AppKitPlaceholder(__func__); }
@end

@implementation NSCoder (AppKitPlaceholders)
- (null_unspecified NSColor *)decodeNXColor { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionView (AppKitPlaceholders)
- (nonnull NSCollectionViewItem *)newItemForRepresentedObject:(nonnull id)object { AppKitPlaceholder(__func__); }
- (NSCollectionViewItem *)itemPrototype { AppKitPlaceholder(__func__); }
- (void)setItemPrototype:(NSCollectionViewItem *)value { AppKitPlaceholder(__func__); }
- (NSUInteger)maxNumberOfRows { AppKitPlaceholder(__func__); }
- (void)setMaxNumberOfRows:(NSUInteger)value { AppKitPlaceholder(__func__); }
- (NSUInteger)maxNumberOfColumns { AppKitPlaceholder(__func__); }
- (void)setMaxNumberOfColumns:(NSUInteger)value { AppKitPlaceholder(__func__); }
- (NSSize)minItemSize { AppKitPlaceholder(__func__); }
- (void)setMinItemSize:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)maxItemSize { AppKitPlaceholder(__func__); }
- (void)setMaxItemSize:(NSSize)value { AppKitPlaceholder(__func__); }
@end

@implementation NSCollectionViewLayout (AppKitPlaceholders)
+ (Class)layoutAttributesClass { AppKitPlaceholder(__func__); }
+ (Class)invalidationContextClass { AppKitPlaceholder(__func__); }
- (void)prepareLayout { AppKitPlaceholder(__func__); }
- (nonnull NSArray<__kindof NSCollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForDropTargetAtPoint:(NSPoint)pointInCollectionView { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)layoutAttributesForInterItemGapBeforeIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
- (BOOL)shouldInvalidateLayoutForBoundsChange:(NSRect)newBounds { AppKitPlaceholder(__func__); }
- (nonnull NSCollectionViewLayoutInvalidationContext *)invalidationContextForBoundsChange:(NSRect)newBounds { AppKitPlaceholder(__func__); }
- (BOOL)shouldInvalidateLayoutForPreferredLayoutAttributes:(nonnull NSCollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(nonnull NSCollectionViewLayoutAttributes *)originalAttributes { AppKitPlaceholder(__func__); }
- (nonnull NSCollectionViewLayoutInvalidationContext *)invalidationContextForPreferredLayoutAttributes:(nonnull NSCollectionViewLayoutAttributes *)preferredAttributes withOriginalAttributes:(nonnull NSCollectionViewLayoutAttributes *)originalAttributes { AppKitPlaceholder(__func__); }
- (NSPoint)targetContentOffsetForProposedContentOffset:(NSPoint)proposedContentOffset withScrollingVelocity:(NSPoint)velocity { AppKitPlaceholder(__func__); }
- (NSPoint)targetContentOffsetForProposedContentOffset:(NSPoint)proposedContentOffset { AppKitPlaceholder(__func__); }
- (NSSize)collectionViewContentSize { AppKitPlaceholder(__func__); }
- (void)prepareForCollectionViewUpdates:(nonnull NSArray<NSCollectionViewUpdateItem *> *)updateItems { AppKitPlaceholder(__func__); }
- (void)finalizeCollectionViewUpdates { AppKitPlaceholder(__func__); }
- (void)prepareForAnimatedBoundsChange:(NSRect)oldBounds { AppKitPlaceholder(__func__); }
- (void)finalizeAnimatedBoundsChange { AppKitPlaceholder(__func__); }
- (void)prepareForTransitionToLayout:(nonnull NSCollectionViewLayout *)newLayout { AppKitPlaceholder(__func__); }
- (void)prepareForTransitionFromLayout:(nonnull NSCollectionViewLayout *)oldLayout { AppKitPlaceholder(__func__); }
- (void)finalizeLayoutTransition { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingItemAtIndexPath:(nonnull NSIndexPath *)itemIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingItemAtIndexPath:(nonnull NSIndexPath *)itemIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingSupplementaryElementOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)elementIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingSupplementaryElementOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)elementIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)initialLayoutAttributesForAppearingDecorationElementOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)decorationIndexPath { AppKitPlaceholder(__func__); }
- (nullable NSCollectionViewLayoutAttributes *)finalLayoutAttributesForDisappearingDecorationElementOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind atIndexPath:(nonnull NSIndexPath *)decorationIndexPath { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToDeleteForSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToDeleteForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToInsertForSupplementaryViewOfKind:(nonnull NSCollectionViewSupplementaryElementKind)elementKind { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSIndexPath *> *)indexPathsToInsertForDecorationViewOfKind:(nonnull NSCollectionViewDecorationElementKind)elementKind { AppKitPlaceholder(__func__); }
@end

@implementation NSColor (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (nullable NSColor *)colorNamed:(nonnull NSColorName)name bundle:(nullable NSBundle *)bundle { AppKitPlaceholder(__func__); }
+ (nullable NSColor *)colorNamed:(nonnull NSColorName)name { AppKitPlaceholder(__func__); }
+ (nonnull NSColor *)colorWithPatternImage:(nonnull NSImage *)image { AppKitPlaceholder(__func__); }
+ (NSColor *)scrubberTexturedBackgroundColor { AppKitPlaceholder(__func__); }
- (NSImage *)patternImage { AppKitPlaceholder(__func__); }
+ (nullable NSColor *)colorFromPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
- (void)writeToPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
+ (nonnull NSColor *)colorWithCIColor:(nonnull CIColor *)color { AppKitPlaceholder(__func__); }
@end

@implementation NSControl (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedStringValue { AppKitPlaceholder(__func__); }
- (void)setAttributedStringValue:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (NSSize)sizeThatFits:(NSSize)size { AppKitPlaceholder(__func__); }
- (void)sizeToFit { AppKitPlaceholder(__func__); }
- (BOOL)usesSingleLineMode { AppKitPlaceholder(__func__); }
- (void)setUsesSingleLineMode:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSWritingDirection)baseWritingDirection { AppKitPlaceholder(__func__); }
- (void)setBaseWritingDirection:(NSWritingDirection)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsExpansionToolTips { AppKitPlaceholder(__func__); }
- (void)setAllowsExpansionToolTips:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)expansionFrameWithFrame:(NSRect)contentFrame { AppKitPlaceholder(__func__); }
- (void)drawWithExpansionFrame:(NSRect)contentFrame inView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nullable NSText *)currentEditor { AppKitPlaceholder(__func__); }
- (void)editWithFrame:(NSRect)rect editor:(nonnull NSText *)textObj delegate:(nullable id)delegate event:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)selectWithFrame:(NSRect)rect editor:(nonnull NSText *)textObj delegate:(nullable id)delegate start:(NSInteger)selStart length:(NSInteger)selLength { AppKitPlaceholder(__func__); }
- (void)endEditing:(nonnull NSText *)textObj { AppKitPlaceholder(__func__); }
- (void)setFloatingPointFormat:(BOOL)autoRange left:(NSUInteger)leftDigits right:(NSUInteger)rightDigits { AppKitPlaceholder(__func__); }
- (void)setNeedsDisplay { AppKitPlaceholder(__func__); }
- (void)calcSize { AppKitPlaceholder(__func__); }
- (void)updateCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (void)updateCellInside:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (void)drawCellInside:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (void)drawCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (void)selectCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
- (void)addTarget:(nullable id)target action:(nonnull SEL)action forControlEvents:(NSControlEvents)controlEvents { AppKitPlaceholder(__func__); }
- (void)removeTarget:(nullable id)target action:(nullable SEL)action forControlEvents:(NSControlEvents)controlEvents { AppKitPlaceholder(__func__); }
- (void)invalidateIntrinsicContentSizeForCell:(nonnull NSCell *)cell { AppKitPlaceholder(__func__); }
@end

@implementation NSCursor (AppKitPlaceholders)
- (nonnull instancetype)initWithImage:(nonnull NSImage *)newImage hotSpot:(NSPoint)point { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSImage *)image { AppKitPlaceholder(__func__); }
- (NSPoint)hotSpot { AppKitPlaceholder(__func__); }
+ (NSCursor *)zoomInCursor { AppKitPlaceholder(__func__); }
+ (NSCursor *)zoomOutCursor { AppKitPlaceholder(__func__); }
+ (NSCursor *)columnResizeCursor { AppKitPlaceholder(__func__); }
+ (nonnull NSCursor *)columnResizeCursorInDirections:(NSHorizontalDirections)directions { AppKitPlaceholder(__func__); }
+ (NSCursor *)rowResizeCursor { AppKitPlaceholder(__func__); }
+ (nonnull NSCursor *)rowResizeCursorInDirections:(NSVerticalDirections)directions { AppKitPlaceholder(__func__); }
+ (nonnull NSCursor *)frameResizeCursorFromPosition:(NSCursorFrameResizePosition)position inDirections:(NSCursorFrameResizeDirections)directions { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithImage:(nonnull NSImage *)newImage foregroundColorHint:(nullable NSColor *)fg backgroundColorHint:(nullable NSColor *)bg hotSpot:(NSPoint)hotSpot { AppKitPlaceholder(__func__); }
@end

@implementation NSDocument (AppKitPlaceholders)
- (BOOL)shouldRunSavePanelWithAccessoryView { AppKitPlaceholder(__func__); }
- (BOOL)saveToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName forSaveOperation:(NSSaveOperationType)saveOperation error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable NSData *)dataRepresentationOfType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (nullable NSDictionary *)fileAttributesToWriteToFile:(nonnull NSString *)fullDocumentPath ofType:(nonnull NSString *)documentTypeName saveOperation:(NSSaveOperationType)saveOperationType { AppKitPlaceholder(__func__); }
- (nullable NSString *)fileName { AppKitPlaceholder(__func__); }
- (nullable NSFileWrapper *)fileWrapperRepresentationOfType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (nullable id)initWithContentsOfFile:(nonnull NSString *)absolutePath ofType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (nullable id)initWithContentsOfURL:(nonnull NSURL *)url ofType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (BOOL)loadDataRepresentation:(nonnull NSData *)data ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (BOOL)loadFileWrapperRepresentation:(nonnull NSFileWrapper *)wrapper ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (void)printShowingPrintPanel:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)readFromFile:(nonnull NSString *)fileName ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (BOOL)readFromURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (BOOL)revertToSavedFromFile:(nonnull NSString *)fileName ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (BOOL)revertToSavedFromURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (NSInteger)runModalPageLayoutWithPrintInfo:(nonnull NSPrintInfo *)printInfo { AppKitPlaceholder(__func__); }
- (void)saveToFile:(nonnull NSString *)fileName saveOperation:(NSSaveOperationType)saveOperation delegate:(nullable id)delegate didSaveSelector:(nullable SEL)didSaveSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)setFileName:(nullable NSString *)fileName { AppKitPlaceholder(__func__); }
- (BOOL)writeToFile:(nonnull NSString *)fileName ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (BOOL)writeToFile:(nonnull NSString *)fullDocumentPath ofType:(nonnull NSString *)documentTypeName originalFile:(nullable NSString *)fullOriginalDocumentPath saveOperation:(NSSaveOperationType)saveOperationType { AppKitPlaceholder(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (BOOL)writeWithBackupToFile:(nonnull NSString *)fullDocumentPath ofType:(nonnull NSString *)documentTypeName saveOperation:(NSSaveOperationType)saveOperationType { AppKitPlaceholder(__func__); }
- (NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
- (void)setUserActivity:(NSUserActivity *)value { AppKitPlaceholder(__func__); }
- (void)updateUserActivityState:(nonnull NSUserActivity *)activity { AppKitPlaceholder(__func__); }
- (NSString *)lastComponentOfFileName { AppKitPlaceholder(__func__); }
- (void)setLastComponentOfFileName:(NSString *)value { AppKitPlaceholder(__func__); }
- (nullable id)handleSaveScriptCommand:(nonnull NSScriptCommand *)command { AppKitPlaceholder(__func__); }
- (nullable id)handleCloseScriptCommand:(nonnull NSCloseCommand *)command { AppKitPlaceholder(__func__); }
- (nullable id)handlePrintScriptCommand:(nonnull NSScriptCommand *)command { AppKitPlaceholder(__func__); }
- (NSScriptObjectSpecifier *)objectSpecifier { AppKitPlaceholder(__func__); }
- (void)restoreDocumentWindowWithIdentifier:(nonnull NSUserInterfaceItemIdentifier)identifier state:(nonnull NSCoder *)state completionHandler:(nonnull void (^)(NSWindow * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (void)encodeRestorableStateWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)encodeRestorableStateWithCoder:(nonnull NSCoder *)coder backgroundQueue:(nonnull NSOperationQueue *)queue { AppKitPlaceholder(__func__); }
- (void)restoreStateWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)invalidateRestorableState { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)restorableStateKeyPaths { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<Class> *)allowedClassesForRestorableStateKeyPath:(nonnull NSString *)keyPath { AppKitPlaceholder(__func__); }
@end

@implementation NSDocumentController (AppKitPlaceholders)
- (nullable id)openDocumentWithContentsOfURL:(nonnull NSURL *)url display:(BOOL)displayDocument error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (BOOL)reopenDocumentForURL:(nullable NSURL *)url withContentsOfURL:(nonnull NSURL *)contentsURL error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable NSArray *)fileExtensionsFromType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (nullable NSString *)typeFromFileExtension:(nonnull NSString *)fileNameExtensionOrHFSFileType { AppKitPlaceholder(__func__); }
- (nullable id)documentForFileName:(nonnull NSString *)fileName { AppKitPlaceholder(__func__); }
- (nullable NSArray *)fileNamesFromRunningOpenPanel { AppKitPlaceholder(__func__); }
- (nullable id)makeDocumentWithContentsOfFile:(nonnull NSString *)fileName ofType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (nullable id)makeDocumentWithContentsOfURL:(nonnull NSURL *)url ofType:(null_unspecified NSString *)type { AppKitPlaceholder(__func__); }
- (nullable id)makeUntitledDocumentOfType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
- (nullable id)openDocumentWithContentsOfFile:(nonnull NSString *)fileName display:(BOOL)display { AppKitPlaceholder(__func__); }
- (nullable id)openDocumentWithContentsOfURL:(nonnull NSURL *)url display:(BOOL)display { AppKitPlaceholder(__func__); }
- (nullable id)openUntitledDocumentOfType:(nonnull NSString *)type display:(BOOL)display { AppKitPlaceholder(__func__); }
- (void)setShouldCreateUI:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)shouldCreateUI { AppKitPlaceholder(__func__); }
@end

@implementation NSEvent (AppKitPlaceholders)
- (NSGraphicsContext *)context { AppKitPlaceholder(__func__); }
- (nullable NSString *)charactersByApplyingModifiers:(NSEventModifierFlags)modifiers { AppKitPlaceholder(__func__); }
- (NSInteger)trackingNumber { AppKitPlaceholder(__func__); }
- (void *)userData { AppKitPlaceholder(__func__); }
- (const void *)eventRef { AppKitPlaceholder(__func__); }
+ (nullable NSEvent *)eventWithEventRef:(nonnull const void *)eventRef { AppKitPlaceholder(__func__); }
- (CGEventRef)CGEvent { AppKitPlaceholder(__func__); }
+ (nullable NSEvent *)eventWithCGEvent:(nonnull CGEventRef)cgEvent { AppKitPlaceholder(__func__); }
+ (BOOL)isMouseCoalescingEnabled { AppKitPlaceholder(__func__); }
+ (void)setMouseCoalescingEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSUInteger)deviceID { AppKitPlaceholder(__func__); }
- (NSInteger)absoluteX { AppKitPlaceholder(__func__); }
- (NSInteger)absoluteY { AppKitPlaceholder(__func__); }
- (NSInteger)absoluteZ { AppKitPlaceholder(__func__); }
- (NSEventButtonMask)buttonMask { AppKitPlaceholder(__func__); }
- (NSPoint)tilt { AppKitPlaceholder(__func__); }
- (float)tangentialPressure { AppKitPlaceholder(__func__); }
- (id)vendorDefined { AppKitPlaceholder(__func__); }
- (NSUInteger)vendorID { AppKitPlaceholder(__func__); }
- (NSUInteger)tabletID { AppKitPlaceholder(__func__); }
- (NSUInteger)pointingDeviceID { AppKitPlaceholder(__func__); }
- (NSUInteger)systemTabletID { AppKitPlaceholder(__func__); }
- (NSUInteger)vendorPointingDeviceType { AppKitPlaceholder(__func__); }
- (NSUInteger)pointingDeviceSerialNumber { AppKitPlaceholder(__func__); }
- (unsigned long long)uniqueID { AppKitPlaceholder(__func__); }
- (NSUInteger)capabilityMask { AppKitPlaceholder(__func__); }
- (NSPointingDeviceType)pointingDeviceType { AppKitPlaceholder(__func__); }
- (BOOL)isEnteringProximity { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSTouch *> *)touchesMatchingPhase:(NSTouchPhase)phase inView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSTouch *> *)allTouches { AppKitPlaceholder(__func__); }
- (nonnull NSSet<NSTouch *> *)touchesForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSTouch *> *)coalescedTouchesForTouch:(nonnull NSTouch *)touch { AppKitPlaceholder(__func__); }
- (NSInteger)stage { AppKitPlaceholder(__func__); }
- (CGFloat)stageTransition { AppKitPlaceholder(__func__); }
- (NSEventMask)associatedEventsMask { AppKitPlaceholder(__func__); }
- (NSPressureBehavior)pressureBehavior { AppKitPlaceholder(__func__); }
+ (BOOL)isTouchSwipeNavigationEnabled { AppKitPlaceholder(__func__); }
+ (BOOL)isSwipeTrackingFromScrollEventsEnabled { AppKitPlaceholder(__func__); }
- (void)trackSwipeEventWithOptions:(NSEventSwipeTrackingOptions)options dampenAmountThresholdMin:(CGFloat)minDampenThreshold max:(CGFloat)maxDampenThreshold usingHandler:(nonnull void (^)(CGFloat, NSEventPhase, BOOL, BOOL * _Nonnull))trackingHandler { AppKitPlaceholder(__func__); }
+ (void)startPeriodicEventsAfterDelay:(NSTimeInterval)delay withPeriod:(NSTimeInterval)period { AppKitPlaceholder(__func__); }
+ (void)stopPeriodicEvents { AppKitPlaceholder(__func__); }
+ (nullable NSEvent *)enterExitEventWithType:(NSEventType)type location:(NSPoint)location modifierFlags:(NSEventModifierFlags)flags timestamp:(NSTimeInterval)time windowNumber:(NSInteger)wNum context:(nullable NSGraphicsContext *)unusedPassNil eventNumber:(NSInteger)eNum trackingNumber:(NSInteger)tNum userData:(nullable void *)data { AppKitPlaceholder(__func__); }
+ (NSPoint)mouseLocation { AppKitPlaceholder(__func__); }
+ (NSEventModifierFlags)modifierFlags { AppKitPlaceholder(__func__); }
+ (NSUInteger)pressedMouseButtons { AppKitPlaceholder(__func__); }
+ (NSTimeInterval)doubleClickInterval { AppKitPlaceholder(__func__); }
+ (NSTimeInterval)keyRepeatDelay { AppKitPlaceholder(__func__); }
+ (NSTimeInterval)keyRepeatInterval { AppKitPlaceholder(__func__); }
+ (nullable id)addGlobalMonitorForEventsMatchingMask:(NSEventMask)mask handler:(nonnull void (^)(NSEvent * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
+ (nullable id)addLocalMonitorForEventsMatchingMask:(NSEventMask)mask handler:(nonnull NSEvent * _Nullable (^)(NSEvent * _Nonnull __strong))block { AppKitPlaceholder(__func__); }
+ (void)removeMonitor:(nonnull id)eventMonitor { AppKitPlaceholder(__func__); }
@end

@implementation NSFileManager (AppKitPlaceholders)
+ (nonnull instancetype)fileManagerWithAuthorization:(nonnull NSWorkspaceAuthorization *)authorization { AppKitPlaceholder(__func__); }
@end

@implementation NSFileWrapper (AppKitPlaceholders)
- (NSImage *)icon { AppKitPlaceholder(__func__); }
- (void)setIcon:(NSImage *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSFont (AppKitPlaceholders)
+ (nullable NSFont *)fontWithName:(nonnull NSString *)fontName matrix:(nonnull const CGFloat *)fontMatrix { AppKitPlaceholder(__func__); }
+ (nullable NSFont *)fontWithDescriptor:(nonnull NSFontDescriptor *)fontDescriptor size:(CGFloat)fontSize { AppKitPlaceholder(__func__); }
+ (nullable NSFont *)fontWithDescriptor:(nonnull NSFontDescriptor *)fontDescriptor textTransform:(nullable NSAffineTransform *)textTransform { AppKitPlaceholder(__func__); }
+ (void)setUserFont:(nullable NSFont *)font { AppKitPlaceholder(__func__); }
+ (void)setUserFixedPitchFont:(nullable NSFont *)font { AppKitPlaceholder(__func__); }
+ (nonnull NSFont *)systemFontOfSize:(CGFloat)fontSize weight:(NSFontWeight)weight width:(NSFontWidth)width { AppKitPlaceholder(__func__); }
- (const CGFloat *)matrix { AppKitPlaceholder(__func__); }
- (NSFontDescriptor *)fontDescriptor { AppKitPlaceholder(__func__); }
- (NSAffineTransform *)textTransform { AppKitPlaceholder(__func__); }
- (NSUInteger)numberOfGlyphs { AppKitPlaceholder(__func__); }
- (NSStringEncoding)mostCompatibleStringEncoding { AppKitPlaceholder(__func__); }
- (NSCharacterSet *)coveredCharacterSet { AppKitPlaceholder(__func__); }
- (NSRect)boundingRectForCGGlyph:(CGGlyph)glyph { AppKitPlaceholder(__func__); }
- (NSSize)advancementForCGGlyph:(CGGlyph)glyph { AppKitPlaceholder(__func__); }
- (void)getBoundingRects:(nonnull NSRectArray)bounds forCGGlyphs:(nonnull const CGGlyph *)glyphs count:(NSUInteger)glyphCount { AppKitPlaceholder(__func__); }
- (void)getAdvancements:(nonnull NSSizeArray)advancements forCGGlyphs:(nonnull const CGGlyph *)glyphs count:(NSUInteger)glyphCount { AppKitPlaceholder(__func__); }
- (void)set { AppKitPlaceholder(__func__); }
- (void)setInContext:(nonnull NSGraphicsContext *)graphicsContext { AppKitPlaceholder(__func__); }
- (NSFont *)verticalFont { AppKitPlaceholder(__func__); }
- (BOOL)isVertical { AppKitPlaceholder(__func__); }
- (NSGlyph)glyphWithName:(nonnull NSString *)name { AppKitPlaceholder(__func__); }
- (NSRect)boundingRectForGlyph:(NSGlyph)glyph { AppKitPlaceholder(__func__); }
- (NSSize)advancementForGlyph:(NSGlyph)glyph { AppKitPlaceholder(__func__); }
- (void)getBoundingRects:(nonnull NSRectArray)bounds forGlyphs:(nonnull const NSGlyph *)glyphs count:(NSUInteger)glyphCount { AppKitPlaceholder(__func__); }
- (void)getAdvancements:(nonnull NSSizeArray)advancements forGlyphs:(nonnull const NSGlyph *)glyphs count:(NSUInteger)glyphCount { AppKitPlaceholder(__func__); }
- (void)getAdvancements:(nonnull NSSizeArray)advancements forPackedGlyphs:(nonnull const void *)packedGlyphs length:(NSUInteger)length { AppKitPlaceholder(__func__); }
- (NSFont *)printerFont { AppKitPlaceholder(__func__); }
- (NSFont *)screenFont { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)screenFontWithRenderingMode:(NSFontRenderingMode)renderingMode { AppKitPlaceholder(__func__); }
- (NSFontRenderingMode)renderingMode { AppKitPlaceholder(__func__); }
+ (nonnull NSFont *)preferredFontForTextStyle:(nonnull NSFontTextStyle)style options:(nonnull NSDictionary<NSFontTextStyleOptionKey,id> *)options { AppKitPlaceholder(__func__); }
@end

@implementation NSFontDescriptor (AppKitPlaceholders)
+ (nonnull NSFontDescriptor *)preferredFontDescriptorForTextStyle:(nonnull NSFontTextStyle)style options:(nonnull NSDictionary<NSFontTextStyleOptionKey,id> *)options { AppKitPlaceholder(__func__); }
@end

@implementation NSFontManager (AppKitPlaceholders)
- (BOOL)fontNamed:(nonnull NSString *)fName hasTraits:(NSFontTraitMask)someTraits { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSString *> *)availableFontNamesWithTraits:(NSFontTraitMask)someTraits { AppKitPlaceholder(__func__); }
- (void)addFontTrait:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)removeFontTrait:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)modifyFontViaPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)modifyFont:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontFontPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)orderFrontStylesPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSFormCell (AppKitPlaceholders)
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSGestureRecognizer (AppKitPlaceholders)
- (NSTouchTypeMask)allowedTouchTypes { AppKitPlaceholder(__func__); }
- (void)setAllowedTouchTypes:(NSTouchTypeMask)value { AppKitPlaceholder(__func__); }
- (NSGestureRecognizerState)state { AppKitPlaceholder(__func__); }
- (void)setState:(NSGestureRecognizerState)value { AppKitPlaceholder(__func__); }
- (void)reset { AppKitPlaceholder(__func__); }
- (BOOL)canPreventGestureRecognizer:(nonnull NSGestureRecognizer *)preventedGestureRecognizer { AppKitPlaceholder(__func__); }
- (BOOL)canBePreventedByGestureRecognizer:(nonnull NSGestureRecognizer *)preventingGestureRecognizer { AppKitPlaceholder(__func__); }
- (BOOL)shouldRequireFailureOfGestureRecognizer:(nonnull NSGestureRecognizer *)otherGestureRecognizer { AppKitPlaceholder(__func__); }
- (BOOL)shouldBeRequiredToFailByGestureRecognizer:(nonnull NSGestureRecognizer *)otherGestureRecognizer { AppKitPlaceholder(__func__); }
- (void)mouseDown:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)rightMouseDown:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)otherMouseDown:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)mouseUp:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)rightMouseUp:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)otherMouseUp:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)mouseDragged:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)rightMouseDragged:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)otherMouseDragged:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)mouseCancelled:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)keyDown:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)keyUp:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)flagsChanged:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)tabletPoint:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)magnifyWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)rotateWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)pressureChangeWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)touchesBeganWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)touchesMovedWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)touchesEndedWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)touchesCancelledWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
@end

@implementation NSGlyphInfo (AppKitPlaceholders)
+ (nullable NSGlyphInfo *)glyphInfoWithGlyphName:(nonnull NSString *)glyphName forFont:(nonnull NSFont *)font baseString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
+ (nullable NSGlyphInfo *)glyphInfoWithGlyph:(NSGlyph)glyph forFont:(nonnull NSFont *)font baseString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
+ (nullable NSGlyphInfo *)glyphInfoWithCharacterIdentifier:(NSUInteger)cid collection:(NSCharacterCollection)characterCollection baseString:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (NSString *)glyphName { AppKitPlaceholder(__func__); }
- (NSUInteger)characterIdentifier { AppKitPlaceholder(__func__); }
- (NSCharacterCollection)characterCollection { AppKitPlaceholder(__func__); }
@end

@implementation NSGraphicsContext (AppKitPlaceholders)
+ (nullable NSGraphicsContext *)graphicsContextWithAttributes:(nonnull NSDictionary<NSGraphicsContextAttributeKey,id> *)attributes { AppKitPlaceholder(__func__); }
- (NSDictionary<NSGraphicsContextAttributeKey,id> *)attributes { AppKitPlaceholder(__func__); }
- (NSColorRenderingIntent)colorRenderingIntent { AppKitPlaceholder(__func__); }
- (void)setColorRenderingIntent:(NSColorRenderingIntent)value { AppKitPlaceholder(__func__); }
- (CIContext *)CIContext { AppKitPlaceholder(__func__); }
+ (void)setGraphicsState:(NSInteger)gState { AppKitPlaceholder(__func__); }
- (null_unspecified id)focusStack { AppKitPlaceholder(__func__); }
- (void)setFocusStack:(null_unspecified id)stack { AppKitPlaceholder(__func__); }
+ (nonnull NSGraphicsContext *)graphicsContextWithGraphicsPort:(nonnull void *)graphicsPort flipped:(BOOL)initialFlippedState { AppKitPlaceholder(__func__); }
- (void *)graphicsPort { AppKitPlaceholder(__func__); }
@end

@implementation NSImage (AppKitPlaceholders)
+ (nullable instancetype)imageWithSystemSymbolName:(nonnull NSString *)name accessibilityDescription:(nullable NSString *)description { AppKitPlaceholder(__func__); }
+ (nullable instancetype)imageWithSystemSymbolName:(nonnull NSString *)name variableValue:(double)value accessibilityDescription:(nullable NSString *)description { AppKitPlaceholder(__func__); }
+ (nullable instancetype)imageWithSymbolName:(nonnull NSString *)name variableValue:(double)value { AppKitPlaceholder(__func__); }
+ (nullable instancetype)imageWithSymbolName:(nonnull NSString *)name bundle:(nullable NSBundle *)bundle variableValue:(double)value { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithContentsOfFile:(nonnull NSString *)fileName { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (nullable instancetype)initByReferencingFile:(nonnull NSString *)fileName { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initByReferencingURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithDataIgnoringOrientation:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)imageWithSize:(NSSize)size flipped:(BOOL)drawingHandlerShouldBeCalledWithFlippedContext drawingHandler:(nonnull BOOL (^)(NSRect))drawingHandler { AppKitPlaceholder(__func__); }
- (NSColor *)backgroundColor { AppKitPlaceholder(__func__); }
- (void)setBackgroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (BOOL)usesEPSOnResolutionMismatch { AppKitPlaceholder(__func__); }
- (void)setUsesEPSOnResolutionMismatch:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)prefersColorMatch { AppKitPlaceholder(__func__); }
- (void)setPrefersColorMatch:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)matchesOnMultipleResolution { AppKitPlaceholder(__func__); }
- (void)setMatchesOnMultipleResolution:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)matchesOnlyOnBestFittingAxis { AppKitPlaceholder(__func__); }
- (void)setMatchesOnlyOnBestFittingAxis:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)drawRepresentation:(nonnull NSImageRep *)imageRep inRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)drawInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)recache { AppKitPlaceholder(__func__); }
- (NSData *)TIFFRepresentation { AppKitPlaceholder(__func__); }
- (nullable NSData *)TIFFRepresentationUsingCompression:(NSTIFFCompression)comp factor:(float)factor { AppKitPlaceholder(__func__); }
- (void)addRepresentations:(nonnull NSArray<NSImageRep *> *)imageReps { AppKitPlaceholder(__func__); }
- (id<NSImageDelegate>)delegate { AppKitPlaceholder(__func__); }
- (void)setDelegate:(id<NSImageDelegate>)value { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageUnfilteredTypes { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (NSImageCacheMode)cacheMode { AppKitPlaceholder(__func__); }
- (void)setCacheMode:(NSImageCacheMode)value { AppKitPlaceholder(__func__); }
- (nullable NSImageRep *)bestRepresentationForRect:(NSRect)rect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSImageHintKey,id> *)hints { AppKitPlaceholder(__func__); }
- (BOOL)hitTestRect:(NSRect)testRectDestSpace withImageDestinationRect:(NSRect)imageRectDestSpace context:(nullable NSGraphicsContext *)context hints:(nullable NSDictionary<NSImageHintKey,id> *)hints flipped:(BOOL)flipped { AppKitPlaceholder(__func__); }
- (CGFloat)recommendedLayerContentsScale:(CGFloat)preferredContentsScale { AppKitPlaceholder(__func__); }
- (nonnull id)layerContentsForContentsScale:(CGFloat)layerContentsScale { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)capInsets { AppKitPlaceholder(__func__); }
- (void)setCapInsets:(NSEdgeInsets)value { AppKitPlaceholder(__func__); }
- (NSImageResizingMode)resizingMode { AppKitPlaceholder(__func__); }
- (void)setResizingMode:(NSImageResizingMode)value { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageWithSymbolConfiguration:(nonnull NSImageSymbolConfiguration *)configuration { AppKitPlaceholder(__func__); }
- (NSImageSymbolConfiguration *)symbolConfiguration { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)imageWithLocale:(nullable NSLocale *)locale __attribute__((swift_name("withLocale(_:)"))) { AppKitPlaceholder(__func__); }
- (NSLocale *)locale { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSString *> *)imageUnfilteredFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSString *> *)imageFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imagePasteboardTypes { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithIconRef:(nonnull IconRef)iconRef { AppKitPlaceholder(__func__); }
- (null_unspecified NSImageRep *)bestRepresentationForDevice:(null_unspecified NSDictionary *)deviceDescription { AppKitPlaceholder(__func__); }
- (void)setScalesWhenResized:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)scalesWhenResized { AppKitPlaceholder(__func__); }
- (void)setDataRetained:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)isDataRetained { AppKitPlaceholder(__func__); }
- (void)setCachedSeparately:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)isCachedSeparately { AppKitPlaceholder(__func__); }
- (void)setCacheDepthMatchesImageDepth:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)cacheDepthMatchesImageDepth { AppKitPlaceholder(__func__); }
- (void)dissolveToPoint:(NSPoint)point fraction:(CGFloat)fraction { AppKitPlaceholder(__func__); }
- (void)dissolveToPoint:(NSPoint)point fromRect:(NSRect)rect fraction:(CGFloat)fraction { AppKitPlaceholder(__func__); }
- (void)compositeToPoint:(NSPoint)point operation:(NSCompositingOperation)operation { AppKitPlaceholder(__func__); }
- (void)compositeToPoint:(NSPoint)point fromRect:(NSRect)rect operation:(NSCompositingOperation)operation { AppKitPlaceholder(__func__); }
- (void)compositeToPoint:(NSPoint)point operation:(NSCompositingOperation)operation fraction:(CGFloat)fraction { AppKitPlaceholder(__func__); }
- (void)compositeToPoint:(NSPoint)point fromRect:(NSRect)rect operation:(NSCompositingOperation)operation fraction:(CGFloat)fraction { AppKitPlaceholder(__func__); }
- (void)lockFocusOnRepresentation:(null_unspecified NSImageRep *)imageRepresentation { AppKitPlaceholder(__func__); }
- (void)cancelIncrementalLoad { AppKitPlaceholder(__func__); }
@end

@implementation NSImageRep (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSImageLayoutDirection)layoutDirection { AppKitPlaceholder(__func__); }
- (void)setLayoutDirection:(NSImageLayoutDirection)value { AppKitPlaceholder(__func__); }
+ (void)registerImageRepClass:(nonnull Class)imageRepClass { AppKitPlaceholder(__func__); }
+ (void)unregisterImageRepClass:(nonnull Class)imageRepClass { AppKitPlaceholder(__func__); }
+ (NSArray<Class> *)registeredImageRepClasses { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForFileType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForPasteboardType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForType:(nonnull NSString *)type { AppKitPlaceholder(__func__); }
+ (nullable Class)imageRepClassForData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithData:(nonnull NSData *)data { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSString *> *)imageUnfilteredFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSString *> *)imageFileTypes { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)imagePasteboardTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageUnfilteredTypes { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)imageTypes { AppKitPlaceholder(__func__); }
+ (BOOL)canInitWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
+ (nullable NSImageRep *)imageRepWithContentsOfFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
+ (nullable NSImageRep *)imageRepWithContentsOfURL:(nonnull NSURL *)url { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSImageRep *> *)imageRepsWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
+ (nullable NSImageRep *)imageRepWithPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
@end

@implementation NSImageView (AppKitPlaceholders)
- (void)addSymbolEffect:(nonnull NSSymbolEffect *)symbolEffect { AppKitPlaceholder(__func__); }
- (void)addSymbolEffect:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
- (void)addSymbolEffect:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options animated:(BOOL)animated { AppKitPlaceholder(__func__); }
- (void)removeSymbolEffectOfType:(nonnull NSSymbolEffect *)symbolEffect { AppKitPlaceholder(__func__); }
- (void)removeSymbolEffectOfType:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
- (void)removeSymbolEffectOfType:(nonnull NSSymbolEffect *)symbolEffect options:(nonnull NSSymbolEffectOptions *)options animated:(BOOL)animated { AppKitPlaceholder(__func__); }
- (void)removeAllSymbolEffects { AppKitPlaceholder(__func__); }
- (void)removeAllSymbolEffectsWithOptions:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
- (void)removeAllSymbolEffectsWithOptions:(nonnull NSSymbolEffectOptions *)options animated:(BOOL)animated { AppKitPlaceholder(__func__); }
- (void)setSymbolImage:(nonnull NSImage *)symbolImage withContentTransition:(nonnull NSSymbolContentTransition *)transition { AppKitPlaceholder(__func__); }
- (void)setSymbolImage:(nonnull NSImage *)symbolImage withContentTransition:(nonnull NSSymbolContentTransition *)transition options:(nonnull NSSymbolEffectOptions *)options { AppKitPlaceholder(__func__); }
@end

@implementation NSIndexPath (AppKitPlaceholders)
+ (nonnull NSIndexPath *)indexPathForItem:(NSInteger)item inSection:(NSInteger)section { AppKitPlaceholder(__func__); }
- (NSInteger)item { AppKitPlaceholder(__func__); }
- (NSInteger)section { AppKitPlaceholder(__func__); }
@end

@implementation NSItemProvider (AppKitPlaceholders)
- (void)registerCloudKitShareWithPreparationHandler:(void (^ _Nonnull __strong)(void (^ _Nonnull __strong)(CKShare * _Nullable __strong, CKContainer * _Nullable __strong, NSError * _Nullable __strong)))preparationHandler { AppKitPlaceholder(__func__); }
- (void)registerCloudKitShare:(nonnull CKShare *)share container:(nonnull CKContainer *)container { AppKitPlaceholder(__func__); }
- (NSRect)sourceFrame { AppKitPlaceholder(__func__); }
- (NSRect)containerFrame { AppKitPlaceholder(__func__); }
- (NSSize)preferredPresentationSize { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutConstraint (AppKitPlaceholders)
- (NSString *)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSLayoutManager (AppKitPlaceholders)
- (nonnull NSArray<NSRulerMarker *> *)rulerMarkersForTextView:(nonnull NSTextView *)view paragraphStyle:(nonnull NSParagraphStyle *)style ruler:(nonnull NSRulerView *)ruler { AppKitPlaceholder(__func__); }
- (nullable __kindof NSView *)rulerAccessoryViewForTextView:(nonnull NSTextView *)view paragraphStyle:(nonnull NSParagraphStyle *)style ruler:(nonnull NSRulerView *)ruler enabled:(BOOL)isEnabled { AppKitPlaceholder(__func__); }
- (BOOL)layoutManagerOwnsFirstResponderInWindow:(nonnull NSWindow *)window { AppKitPlaceholder(__func__); }
- (NSTextView *)firstTextView { AppKitPlaceholder(__func__); }
- (NSTextView *)textViewForBeginningOfSelection { AppKitPlaceholder(__func__); }
- (NSGlyph)glyphAtIndex:(NSUInteger)glyphIndex isValidIndex:(nullable BOOL *)isValidIndex { AppKitPlaceholder(__func__); }
- (NSGlyph)glyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (nullable NSRectArray)rectArrayForCharacterRange:(NSRange)charRange withinSelectedCharacterRange:(NSRange)selCharRange inTextContainer:(nonnull NSTextContainer *)container rectCount:(nonnull NSUInteger *)rectCount { AppKitPlaceholder(__func__); }
- (nullable NSRectArray)rectArrayForGlyphRange:(NSRange)glyphRange withinSelectedGlyphRange:(NSRange)selGlyphRange inTextContainer:(nonnull NSTextContainer *)container rectCount:(nonnull NSUInteger *)rectCount { AppKitPlaceholder(__func__); }
- (BOOL)usesScreenFonts { AppKitPlaceholder(__func__); }
- (void)setUsesScreenFonts:(BOOL)value { AppKitPlaceholder(__func__); }
- (nonnull NSFont *)substituteFontForFont:(nonnull NSFont *)originalFont { AppKitPlaceholder(__func__); }
- (void)insertGlyphs:(nonnull const NSGlyph *)glyphs length:(NSUInteger)length forStartingGlyphAtIndex:(NSUInteger)glyphIndex characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (void)insertGlyph:(NSGlyph)glyph atGlyphIndex:(NSUInteger)glyphIndex characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (void)replaceGlyphAtIndex:(NSUInteger)glyphIndex withGlyph:(NSGlyph)newGlyph { AppKitPlaceholder(__func__); }
- (void)deleteGlyphsInRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setCharacterIndex:(NSUInteger)charIndex forGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (void)setIntAttribute:(NSInteger)attributeTag value:(NSInteger)val forGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (void)invalidateGlyphsOnLayoutInvalidationForGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (NSInteger)intAttribute:(NSInteger)attributeTag forGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable NSGlyph *)glyphBuffer characterIndexes:(nullable NSUInteger *)charIndexBuffer glyphInscriptions:(nullable NSGlyphInscription *)inscribeBuffer elasticBits:(nullable BOOL *)elasticBuffer { AppKitPlaceholder(__func__); }
- (NSUInteger)getGlyphsInRange:(NSRange)glyphRange glyphs:(nullable NSGlyph *)glyphBuffer characterIndexes:(nullable NSUInteger *)charIndexBuffer glyphInscriptions:(nullable NSGlyphInscription *)inscribeBuffer elasticBits:(nullable BOOL *)elasticBuffer bidiLevels:(nullable unsigned char *)bidiLevelBuffer { AppKitPlaceholder(__func__); }
- (NSUInteger)getGlyphs:(nullable NSGlyph *)glyphArray range:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)invalidateLayoutForCharacterRange:(NSRange)charRange isSoft:(BOOL)flag actualCharacterRange:(nullable NSRangePointer)actualCharRange { AppKitPlaceholder(__func__); }
- (void)textStorage:(nonnull NSTextStorage *)str edited:(NSTextStorageEditedOptions)editedMask range:(NSRange)newCharRange changeInLength:(NSInteger)delta invalidatedRange:(NSRange)invalidatedCharRange { AppKitPlaceholder(__func__); }
- (void)setLocations:(nonnull NSPointArray)locations startingGlyphIndexes:(nonnull NSUInteger *)glyphIndexes count:(NSUInteger)count forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)showPackedGlyphs:(nonnull char *)glyphs length:(NSUInteger)glyphLen glyphRange:(NSRange)glyphRange atPoint:(NSPoint)point font:(nonnull NSFont *)font color:(nonnull NSColor *)color printingAdjustment:(NSSize)printingAdjustment { AppKitPlaceholder(__func__); }
- (void)showCGGlyphs:(nonnull const CGGlyph *)glyphs positions:(nonnull const NSPoint *)positions count:(NSUInteger)glyphCount font:(nonnull NSFont *)font matrix:(nonnull NSAffineTransform *)textMatrix attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes inContext:(nonnull NSGraphicsContext *)graphicsContext { AppKitPlaceholder(__func__); }
- (float)hyphenationFactor { AppKitPlaceholder(__func__); }
- (void)setHyphenationFactor:(float)value { AppKitPlaceholder(__func__); }
- (NSGlyphGenerator *)glyphGenerator { AppKitPlaceholder(__func__); }
- (void)setGlyphGenerator:(NSGlyphGenerator *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSMatrix (AppKitPlaceholders)
- (BOOL)tabKeyTraversesCells { AppKitPlaceholder(__func__); }
- (void)setTabKeyTraversesCells:(BOOL)value { AppKitPlaceholder(__func__); }
- (__kindof NSCell *)keyCell { AppKitPlaceholder(__func__); }
- (void)setKeyCell:(__kindof NSCell *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSMenu (AppKitPlaceholders)
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (void)popUpContextMenu:(nonnull NSMenu *)menu withEvent:(nonnull NSEvent *)event forView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
+ (void)popUpContextMenu:(nonnull NSMenu *)menu withEvent:(nonnull NSEvent *)event forView:(nonnull NSView *)view withFont:(nullable NSFont *)font { AppKitPlaceholder(__func__); }
- (BOOL)popUpMenuPositioningItem:(nullable NSMenuItem *)item atLocation:(NSPoint)location inView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
+ (void)setMenuBarVisible:(BOOL)visible { AppKitPlaceholder(__func__); }
+ (BOOL)menuBarVisible { AppKitPlaceholder(__func__); }
- (CGFloat)menuBarHeight { AppKitPlaceholder(__func__); }
- (void)cancelTracking { AppKitPlaceholder(__func__); }
- (void)cancelTrackingWithoutAnimation { AppKitPlaceholder(__func__); }
- (NSMenuItem *)highlightedItem { AppKitPlaceholder(__func__); }
- (NSSize)size { AppKitPlaceholder(__func__); }
- (NSFont *)font { AppKitPlaceholder(__func__); }
- (void)setFont:(NSFont *)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsContextMenuPlugIns { AppKitPlaceholder(__func__); }
- (void)setAllowsContextMenuPlugIns:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)automaticallyInsertsWritingToolsItems { AppKitPlaceholder(__func__); }
- (void)setAutomaticallyInsertsWritingToolsItems:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSUserInterfaceLayoutDirection)userInterfaceLayoutDirection { AppKitPlaceholder(__func__); }
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)value { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)paletteMenuWithColors:(nonnull NSArray<NSColor *> *)colors titles:(nonnull NSArray<NSString *> *)itemTitles selectionHandler:(nullable void (^)(NSMenu * _Nonnull __strong))onSelectionChange { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)paletteMenuWithColors:(nonnull NSArray<NSColor *> *)colors titles:(nonnull NSArray<NSString *> *)itemTitles templateImage:(nonnull NSImage *)image selectionHandler:(nullable void (^)(NSMenu * _Nonnull __strong))onSelectionChange { AppKitPlaceholder(__func__); }
- (NSMenuPresentationStyle)presentationStyle { AppKitPlaceholder(__func__); }
- (void)setPresentationStyle:(NSMenuPresentationStyle)value { AppKitPlaceholder(__func__); }
- (NSMenuSelectionMode)selectionMode { AppKitPlaceholder(__func__); }
- (void)setSelectionMode:(NSMenuSelectionMode)value { AppKitPlaceholder(__func__); }
- (NSArray<NSMenuItem *> *)selectedItems { AppKitPlaceholder(__func__); }
- (void)setSelectedItems:(NSArray<NSMenuItem *> *)value { AppKitPlaceholder(__func__); }
- (void)submenuAction:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSMenuProperties)propertiesToUpdate { AppKitPlaceholder(__func__); }
- (void)setMenuRepresentation:(null_unspecified id)menuRep { AppKitPlaceholder(__func__); }
- (null_unspecified id)menuRepresentation { AppKitPlaceholder(__func__); }
- (void)setContextMenuRepresentation:(null_unspecified id)menuRep { AppKitPlaceholder(__func__); }
- (null_unspecified id)contextMenuRepresentation { AppKitPlaceholder(__func__); }
- (void)setTearOffMenuRepresentation:(null_unspecified id)menuRep { AppKitPlaceholder(__func__); }
- (null_unspecified id)tearOffMenuRepresentation { AppKitPlaceholder(__func__); }
+ (null_unspecified NSZone *)menuZone { AppKitPlaceholder(__func__); }
+ (void)setMenuZone:(null_unspecified NSZone *)zone { AppKitPlaceholder(__func__); }
- (null_unspecified NSMenu *)attachedMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAttached { AppKitPlaceholder(__func__); }
- (void)sizeToFit { AppKitPlaceholder(__func__); }
- (NSPoint)locationForSubmenu:(null_unspecified NSMenu *)submenu { AppKitPlaceholder(__func__); }
- (BOOL)menuChangedMessagesEnabled { AppKitPlaceholder(__func__); }
- (void)setMenuChangedMessagesEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)helpRequested:(nonnull NSEvent *)eventPtr { AppKitPlaceholder(__func__); }
- (BOOL)isTornOff { AppKitPlaceholder(__func__); }
@end

@implementation NSMenuItem (AppKitPlaceholders)
+ (BOOL)usesUserKeyEquivalents { AppKitPlaceholder(__func__); }
+ (void)setUsesUserKeyEquivalents:(BOOL)value { AppKitPlaceholder(__func__); }
+ (NSArray<NSMenuItem *> *)writingToolsItems { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (NSString *)subtitle { AppKitPlaceholder(__func__); }
- (void)setSubtitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)userKeyEquivalent { AppKitPlaceholder(__func__); }
- (BOOL)allowsAutomaticKeyEquivalentLocalization { AppKitPlaceholder(__func__); }
- (void)setAllowsAutomaticKeyEquivalentLocalization:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsAutomaticKeyEquivalentMirroring { AppKitPlaceholder(__func__); }
- (void)setAllowsAutomaticKeyEquivalentMirroring:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSImage *)image { AppKitPlaceholder(__func__); }
- (void)setImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSMenuItemImageVisibility)preferredImageVisibility { AppKitPlaceholder(__func__); }
- (void)setPreferredImageVisibility:(NSMenuItemImageVisibility)value { AppKitPlaceholder(__func__); }
- (NSImage *)onStateImage { AppKitPlaceholder(__func__); }
- (void)setOnStateImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSImage *)offStateImage { AppKitPlaceholder(__func__); }
- (void)setOffStateImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSImage *)mixedStateImage { AppKitPlaceholder(__func__); }
- (void)setMixedStateImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAlternate { AppKitPlaceholder(__func__); }
- (void)setAlternate:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSView *)view { AppKitPlaceholder(__func__); }
- (void)setView:(NSView *)value { AppKitPlaceholder(__func__); }
- (BOOL)isHighlighted { AppKitPlaceholder(__func__); }
- (NSMenuItemBadge *)badge { AppKitPlaceholder(__func__); }
- (void)setBadge:(NSMenuItemBadge *)value { AppKitPlaceholder(__func__); }
- (void)setMnemonicLocation:(NSUInteger)location { AppKitPlaceholder(__func__); }
- (NSUInteger)mnemonicLocation { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)mnemonic { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(nonnull NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
@end

@implementation NSMutableAttributedString (AppKitPlaceholders)
- (void)fixAttributesInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (BOOL)readFromURL:(nonnull NSURL *)url options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (BOOL)readFromData:(nonnull NSData *)data options:(nonnull NSDictionary<NSAttributedStringDocumentReadingOptionKey,id> *)opts documentAttributes:(NSDictionary<NSAttributedStringDocumentAttributeKey,id> * _Nullable __autoreleasing * _Nullable)dict error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (void)fixFontAttributeInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)fixParagraphStyleAttributeInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)fixAttachmentAttributeInRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)superscriptRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)subscriptRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)unscriptRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)applyFontTraits:(NSFontTraitMask)traitMask range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)setAlignment:(NSTextAlignment)alignment range:(NSRange)range { AppKitPlaceholder(__func__); }
- (void)setBaseWritingDirection:(NSWritingDirection)writingDirection range:(NSRange)range { AppKitPlaceholder(__func__); }
- (BOOL)readFromURL:(nonnull NSURL *)url options:(nonnull NSDictionary *)options documentAttributes:(NSDictionary * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (BOOL)readFromData:(nonnull NSData *)data options:(nonnull NSDictionary *)options documentAttributes:(NSDictionary * _Nullable __autoreleasing * _Nullable)dict { AppKitPlaceholder(__func__); }
- (void)updateAttachmentsFromPath:(nonnull NSString *)path { AppKitPlaceholder(__func__); }
@end

@implementation NSMutableParagraphStyle (AppKitPlaceholders)
- (NSWritingDirection)baseWritingDirection { AppKitPlaceholder(__func__); }
- (void)setBaseWritingDirection:(NSWritingDirection)value { AppKitPlaceholder(__func__); }
- (float)hyphenationFactor { AppKitPlaceholder(__func__); }
- (void)setHyphenationFactor:(float)value { AppKitPlaceholder(__func__); }
- (BOOL)usesDefaultHyphenation { AppKitPlaceholder(__func__); }
- (void)setUsesDefaultHyphenation:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSTextTab *> *)tabStops { AppKitPlaceholder(__func__); }
- (void)setTabStops:(NSArray<NSTextTab *> *)value { AppKitPlaceholder(__func__); }
- (CGFloat)defaultTabInterval { AppKitPlaceholder(__func__); }
- (void)setDefaultTabInterval:(CGFloat)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsDefaultTighteningForTruncation { AppKitPlaceholder(__func__); }
- (void)setAllowsDefaultTighteningForTruncation:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSLineBreakStrategy)lineBreakStrategy { AppKitPlaceholder(__func__); }
- (void)setLineBreakStrategy:(NSLineBreakStrategy)value { AppKitPlaceholder(__func__); }
- (NSArray<NSTextList *> *)textLists { AppKitPlaceholder(__func__); }
- (void)setTextLists:(NSArray<NSTextList *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSTextBlock *> *)textBlocks { AppKitPlaceholder(__func__); }
- (void)setTextBlocks:(NSArray<__kindof NSTextBlock *> *)value { AppKitPlaceholder(__func__); }
- (void)addTabStop:(nonnull NSTextTab *)anObject { AppKitPlaceholder(__func__); }
- (void)removeTabStop:(nonnull NSTextTab *)anObject { AppKitPlaceholder(__func__); }
- (void)setParagraphStyle:(nonnull NSParagraphStyle *)obj { AppKitPlaceholder(__func__); }
- (float)tighteningFactorForTruncation { AppKitPlaceholder(__func__); }
- (void)setTighteningFactorForTruncation:(float)value { AppKitPlaceholder(__func__); }
- (NSInteger)headerLevel { AppKitPlaceholder(__func__); }
- (void)setHeaderLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
@end

@implementation NSNib (AppKitPlaceholders)
- (null_unspecified id)initWithContentsOfURL:(null_unspecified NSURL *)nibFileURL { AppKitPlaceholder(__func__); }
- (BOOL)instantiateNibWithExternalNameTable:(null_unspecified NSDictionary *)externalNameTable { AppKitPlaceholder(__func__); }
- (BOOL)instantiateNibWithOwner:(null_unspecified id)owner topLevelObjects:(NSArray * _Null_unspecified __autoreleasing * _Null_unspecified)topLevelObjects { AppKitPlaceholder(__func__); }
@end

@implementation NSObjectController (AppKitPlaceholders)
- (NSManagedObjectContext *)managedObjectContext { AppKitPlaceholder(__func__); }
- (void)setManagedObjectContext:(NSManagedObjectContext *)value { AppKitPlaceholder(__func__); }
- (NSString *)entityName { AppKitPlaceholder(__func__); }
- (void)setEntityName:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPredicate *)fetchPredicate { AppKitPlaceholder(__func__); }
- (void)setFetchPredicate:(NSPredicate *)value { AppKitPlaceholder(__func__); }
- (BOOL)fetchWithRequest:(nullable NSFetchRequest *)fetchRequest merge:(BOOL)merge error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (void)fetch:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)usesLazyFetching { AppKitPlaceholder(__func__); }
- (void)setUsesLazyFetching:(BOOL)value { AppKitPlaceholder(__func__); }
- (nonnull NSFetchRequest *)defaultFetchRequest { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenGLContext (AppKitPlaceholders)
- (void)setPixelBuffer:(nonnull NSOpenGLPixelBuffer *)pixelBuffer cubeMapFace:(GLenum)face mipMapLevel:(GLint)level currentVirtualScreen:(GLint)screen { AppKitPlaceholder(__func__); }
- (nullable NSOpenGLPixelBuffer *)pixelBuffer { AppKitPlaceholder(__func__); }
- (GLenum)pixelBufferCubeMapFace { AppKitPlaceholder(__func__); }
- (GLint)pixelBufferMipMapLevel { AppKitPlaceholder(__func__); }
- (void)setTextureImageToPixelBuffer:(nonnull NSOpenGLPixelBuffer *)pixelBuffer colorBuffer:(GLenum)source { AppKitPlaceholder(__func__); }
@end

@implementation NSOpenPanel (AppKitPlaceholders)
- (nonnull NSArray *)filenames { AppKitPlaceholder(__func__); }
- (void)beginSheetForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes modalForWindow:(nullable NSWindow *)docWindow modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (void)beginForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes modelessDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (NSInteger)runModalForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes { AppKitPlaceholder(__func__); }
- (NSInteger)runModalForTypes:(nullable NSArray *)fileTypes { AppKitPlaceholder(__func__); }
@end

@implementation NSPageLayout (AppKitPlaceholders)
- (void)setAccessoryView:(null_unspecified NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (null_unspecified NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (void)readPrintInfo { AppKitPlaceholder(__func__); }
- (void)writePrintInfo { AppKitPlaceholder(__func__); }
@end

@implementation NSParagraphStyle (AppKitPlaceholders)
- (NSWritingDirection)baseWritingDirection { AppKitPlaceholder(__func__); }
- (float)hyphenationFactor { AppKitPlaceholder(__func__); }
- (BOOL)usesDefaultHyphenation { AppKitPlaceholder(__func__); }
- (NSArray<NSTextTab *> *)tabStops { AppKitPlaceholder(__func__); }
- (CGFloat)defaultTabInterval { AppKitPlaceholder(__func__); }
- (NSArray<NSTextList *> *)textLists { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSTextBlock *> *)textBlocks { AppKitPlaceholder(__func__); }
- (BOOL)allowsDefaultTighteningForTruncation { AppKitPlaceholder(__func__); }
- (NSLineBreakStrategy)lineBreakStrategy { AppKitPlaceholder(__func__); }
- (float)tighteningFactorForTruncation { AppKitPlaceholder(__func__); }
- (NSInteger)headerLevel { AppKitPlaceholder(__func__); }
@end

@implementation NSPasteboard (AppKitPlaceholders)
+ (nonnull NSArray<NSPasteboardType> *)typesFilterableTo:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardByFilteringFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardByFilteringData:(nonnull NSData *)data ofType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
+ (nonnull NSPasteboard *)pasteboardByFilteringTypesInPasteboard:(nonnull NSPasteboard *)pboard { AppKitPlaceholder(__func__); }
- (BOOL)writeFileContents:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
- (nullable NSString *)readFileContentsType:(nullable NSPasteboardType)type toFile:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
- (BOOL)writeFileWrapper:(nonnull NSFileWrapper *)wrapper { AppKitPlaceholder(__func__); }
- (nullable NSFileWrapper *)readFileWrapper { AppKitPlaceholder(__func__); }
@end

@implementation NSPathControl (AppKitPlaceholders)
- (nullable NSPathComponentCell *)clickedPathComponentCell { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPathComponentCell *> *)pathComponentCells { AppKitPlaceholder(__func__); }
- (void)setPathComponentCells:(nonnull NSArray<NSPathComponentCell *> *)cells { AppKitPlaceholder(__func__); }
@end

@implementation NSPersistentDocument (AppKitPlaceholders)
- (BOOL)configurePersistentStoreCoordinatorForURL:(null_unspecified NSURL *)url ofType:(null_unspecified NSString *)fileType error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintInfo (AppKitPlaceholders)
+ (void)setDefaultPrinter:(nullable NSPrinter *)printer { AppKitPlaceholder(__func__); }
+ (NSSize)sizeForPaperName:(nullable NSPrinterPaperName)name { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintOperation (AppKitPlaceholders)
- (void)setAccessoryView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (nullable NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (void)setJobStyleHint:(nullable NSString *)hint { AppKitPlaceholder(__func__); }
- (nullable NSString *)jobStyleHint { AppKitPlaceholder(__func__); }
- (void)setShowPanels:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)showPanels { AppKitPlaceholder(__func__); }
@end

@implementation NSPrintPanel (AppKitPlaceholders)
- (void)setAccessoryView:(nullable NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (nullable NSView *)accessoryView { AppKitPlaceholder(__func__); }
- (void)updateFromPrintInfo { AppKitPlaceholder(__func__); }
- (void)finalWritePrintInfo { AppKitPlaceholder(__func__); }
@end

@implementation NSPrinter (AppKitPlaceholders)
- (NSPrinterTableStatus)statusForTable:(nonnull NSString *)tableName { AppKitPlaceholder(__func__); }
- (BOOL)isKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (BOOL)booleanForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (float)floatForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (int)intForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (NSRect)rectForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (NSSize)sizeForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (nullable NSString *)stringForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (nullable NSArray *)stringListForKey:(nullable NSString *)key inTable:(nonnull NSString *)table { AppKitPlaceholder(__func__); }
- (NSRect)imageRectForPaper:(nullable NSString *)paperName { AppKitPlaceholder(__func__); }
- (BOOL)acceptsBinary { AppKitPlaceholder(__func__); }
- (BOOL)isColor { AppKitPlaceholder(__func__); }
- (BOOL)isFontAvailable:(nullable NSString *)faceName { AppKitPlaceholder(__func__); }
- (BOOL)isOutputStackInReverseOrder { AppKitPlaceholder(__func__); }
+ (nullable NSPrinter *)printerWithName:(nonnull NSString *)name domain:(nullable NSString *)domain includeUnavailable:(BOOL)flag { AppKitPlaceholder(__func__); }
- (nonnull NSString *)domain { AppKitPlaceholder(__func__); }
- (nonnull NSString *)host { AppKitPlaceholder(__func__); }
- (nonnull NSString *)note { AppKitPlaceholder(__func__); }
@end

@implementation NSProgressIndicator (AppKitPlaceholders)
- (NSTimeInterval)animationDelay { AppKitPlaceholder(__func__); }
- (void)setAnimationDelay:(NSTimeInterval)delay { AppKitPlaceholder(__func__); }
- (void)animate:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isBezeled { AppKitPlaceholder(__func__); }
- (void)setBezeled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSControlTint)controlTint { AppKitPlaceholder(__func__); }
- (void)setControlTint:(NSControlTint)value { AppKitPlaceholder(__func__); }
@end

@implementation NSResponder (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)beginGestureWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)endGestureWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)interpretKeyEvents:(nonnull NSArray<NSEvent *> *)eventArray { AppKitPlaceholder(__func__); }
- (void)flushBufferedKeyEvents { AppKitPlaceholder(__func__); }
- (NSMenu *)menu { AppKitPlaceholder(__func__); }
- (void)setMenu:(NSMenu *)value { AppKitPlaceholder(__func__); }
- (void)showContextHelp:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)wantsScrollEventsForSwipeTrackingOnAxis:(NSEventGestureAxis)axis { AppKitPlaceholder(__func__); }
- (BOOL)wantsForwardedScrollEventsForAxis:(NSEventGestureAxis)axis { AppKitPlaceholder(__func__); }
- (nullable id)supplementalTargetForAction:(nonnull SEL)action sender:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)presentError:(nonnull NSError *)error modalForWindow:(nonnull NSWindow *)window delegate:(nullable id)delegate didPresentSelector:(nullable SEL)didPresentSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (BOOL)presentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (nonnull NSError *)willPresentError:(nonnull NSError *)error { AppKitPlaceholder(__func__); }
- (void)performTextFinderAction:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)newWindowForTab:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)showWritingTools:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)performMnemonic:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
- (void)setUserActivity:(NSUserActivity *)value { AppKitPlaceholder(__func__); }
- (void)updateUserActivityState:(nonnull NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
- (NSTouchBar *)touchBar { AppKitPlaceholder(__func__); }
- (void)setTouchBar:(NSTouchBar *)value { AppKitPlaceholder(__func__); }
- (nullable NSTouchBar *)makeTouchBar { AppKitPlaceholder(__func__); }
- (NSInterfaceStyle)interfaceStyle { AppKitPlaceholder(__func__); }
- (void)setInterfaceStyle:(NSInterfaceStyle)interfaceStyle { AppKitPlaceholder(__func__); }
- (void)encodeRestorableStateWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)encodeRestorableStateWithCoder:(nonnull NSCoder *)coder backgroundQueue:(nonnull NSOperationQueue *)queue { AppKitPlaceholder(__func__); }
- (void)restoreStateWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)invalidateRestorableState { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)restorableStateKeyPaths { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<Class> *)allowedClassesForRestorableStateKeyPath:(nonnull NSString *)keyPath { AppKitPlaceholder(__func__); }
@end

@implementation NSSavePanel (AppKitPlaceholders)
- (nonnull NSString *)filename { AppKitPlaceholder(__func__); }
- (nonnull NSString *)directory { AppKitPlaceholder(__func__); }
- (void)setDirectory:(nullable NSString *)path { AppKitPlaceholder(__func__); }
- (nullable NSString *)requiredFileType { AppKitPlaceholder(__func__); }
- (void)setRequiredFileType:(nullable NSString *)type { AppKitPlaceholder(__func__); }
- (void)beginSheetForDirectory:(nullable NSString *)path file:(nullable NSString *)name modalForWindow:(nullable NSWindow *)docWindow modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo { AppKitPlaceholder(__func__); }
- (NSInteger)runModalForDirectory:(nullable NSString *)path file:(nullable NSString *)name { AppKitPlaceholder(__func__); }
- (void)selectText:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)allowedFileTypes { AppKitPlaceholder(__func__); }
- (void)setAllowedFileTypes:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSScreen (AppKitPlaceholders)
+ (BOOL)screensHaveSeparateSpaces { AppKitPlaceholder(__func__); }
- (NSWindowDepth)depth { AppKitPlaceholder(__func__); }
- (NSDictionary<NSDeviceDescriptionKey,id> *)deviceDescription { AppKitPlaceholder(__func__); }
- (NSColorSpace *)colorSpace { AppKitPlaceholder(__func__); }
- (const NSWindowDepth *)supportedWindowDepths { AppKitPlaceholder(__func__); }
- (BOOL)canRepresentDisplayGamut:(NSDisplayGamut)displayGamut { AppKitPlaceholder(__func__); }
- (NSRect)backingAlignedRect:(NSRect)rect options:(NSAlignmentOptions)options { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)safeAreaInsets { AppKitPlaceholder(__func__); }
- (NSRect)auxiliaryTopLeftArea { AppKitPlaceholder(__func__); }
- (NSRect)auxiliaryTopRightArea { AppKitPlaceholder(__func__); }
- (CGDirectDisplayID)CGDirectDisplayID { AppKitPlaceholder(__func__); }
- (NSScreenTouchCapabilities)touchCapabilities { AppKitPlaceholder(__func__); }
- (CGFloat)maximumExtendedDynamicRangeColorComponentValue { AppKitPlaceholder(__func__); }
- (CGFloat)maximumPotentialExtendedDynamicRangeColorComponentValue { AppKitPlaceholder(__func__); }
- (CGFloat)maximumReferenceExtendedDynamicRangeColorComponentValue { AppKitPlaceholder(__func__); }
- (NSTimeInterval)minimumRefreshInterval { AppKitPlaceholder(__func__); }
- (NSTimeInterval)maximumRefreshInterval { AppKitPlaceholder(__func__); }
- (NSTimeInterval)displayUpdateGranularity { AppKitPlaceholder(__func__); }
- (NSTimeInterval)lastDisplayUpdateTimestamp { AppKitPlaceholder(__func__); }
- (nonnull CADisplayLink *)displayLinkWithTarget:(nonnull id)target selector:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (CGFloat)userSpaceScaleFactor { AppKitPlaceholder(__func__); }
@end

@implementation NSScrollView (AppKitPlaceholders)
- (NSRefreshController *)refreshController { AppKitPlaceholder(__func__); }
- (void)setRefreshController:(NSRefreshController *)value { AppKitPlaceholder(__func__); }
+ (Class)rulerViewClass { AppKitPlaceholder(__func__); }
+ (void)setRulerViewClass:(Class)value { AppKitPlaceholder(__func__); }
- (BOOL)rulersVisible { AppKitPlaceholder(__func__); }
- (void)setRulersVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)hasHorizontalRuler { AppKitPlaceholder(__func__); }
- (void)setHasHorizontalRuler:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)hasVerticalRuler { AppKitPlaceholder(__func__); }
- (void)setHasVerticalRuler:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRulerView *)horizontalRulerView { AppKitPlaceholder(__func__); }
- (void)setHorizontalRulerView:(NSRulerView *)value { AppKitPlaceholder(__func__); }
- (NSRulerView *)verticalRulerView { AppKitPlaceholder(__func__); }
- (void)setVerticalRulerView:(NSRulerView *)value { AppKitPlaceholder(__func__); }
- (NSScrollViewFindBarPosition)findBarPosition { AppKitPlaceholder(__func__); }
- (void)setFindBarPosition:(NSScrollViewFindBarPosition)value { AppKitPlaceholder(__func__); }
@end

@implementation NSScroller (AppKitPlaceholders)
+ (CGFloat)scrollerWidthForControlSize:(NSControlSize)controlSize { AppKitPlaceholder(__func__); }
+ (CGFloat)scrollerWidth { AppKitPlaceholder(__func__); }
- (void)setFloatValue:(float)value knobProportion:(CGFloat)proportion { AppKitPlaceholder(__func__); }
- (NSScrollArrowPosition)arrowsPosition { AppKitPlaceholder(__func__); }
- (void)setArrowsPosition:(NSScrollArrowPosition)value { AppKitPlaceholder(__func__); }
- (NSControlTint)controlTint { AppKitPlaceholder(__func__); }
- (void)setControlTint:(NSControlTint)value { AppKitPlaceholder(__func__); }
- (void)highlight:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)trackScrollButtons:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)drawParts { AppKitPlaceholder(__func__); }
- (void)drawArrow:(NSScrollerArrow)whichArrow highlight:(BOOL)flag { AppKitPlaceholder(__func__); }
@end

@implementation NSSearchField (AppKitPlaceholders)
- (NSRect)rectForSearchTextWhenCentered:(BOOL)isCentered { AppKitPlaceholder(__func__); }
- (NSRect)rectForSearchButtonWhenCentered:(BOOL)isCentered { AppKitPlaceholder(__func__); }
- (NSRect)rectForCancelButtonWhenCentered:(BOOL)isCentered { AppKitPlaceholder(__func__); }
- (BOOL)centersPlaceholder { AppKitPlaceholder(__func__); }
- (void)setCentersPlaceholder:(BOOL)value { AppKitPlaceholder(__func__); }
@end

@implementation NSSegmentedCell (AppKitPlaceholders)
- (NSBackgroundStyle)interiorBackgroundStyleForSegment:(NSInteger)segment { AppKitPlaceholder(__func__); }
@end

@implementation NSSegmentedControl (AppKitPlaceholders)
+ (nonnull instancetype)segmentedControlWithLabels:(nonnull NSArray<NSString *> *)labels trackingMode:(NSSegmentSwitchTracking)trackingMode target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)segmentedControlWithImages:(nonnull NSArray<NSImage *> *)images trackingMode:(NSSegmentSwitchTracking)trackingMode target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
@end

@implementation NSSet (AppKitPlaceholders)
+ (nonnull instancetype)setWithCollectionViewIndexPath:(nonnull NSIndexPath *)indexPath { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)setWithCollectionViewIndexPaths:(nonnull NSArray<NSIndexPath *> *)indexPaths { AppKitPlaceholder(__func__); }
- (void)enumerateIndexPathsWithOptions:(NSEnumerationOptions)opts usingBlock:(nonnull void (^)(NSIndexPath * _Nonnull __strong, BOOL * _Nonnull))block { AppKitPlaceholder(__func__); }
@end

@implementation NSSlider (AppKitPlaceholders)
- (BOOL)isVertical { AppKitPlaceholder(__func__); }
- (NSInteger)numberOfTickMarks { AppKitPlaceholder(__func__); }
- (void)setNumberOfTickMarks:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSTickMarkPosition)tickMarkPosition { AppKitPlaceholder(__func__); }
- (void)setTickMarkPosition:(NSTickMarkPosition)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsTickMarkValuesOnly { AppKitPlaceholder(__func__); }
- (void)setAllowsTickMarkValuesOnly:(BOOL)value { AppKitPlaceholder(__func__); }
- (double)tickMarkValueAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfTickMarkAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (double)closestTickMarkValueToValue:(double)value { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)sliderWithTarget:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)sliderWithValue:(double)value minValue:(double)minValue maxValue:(double)maxValue target:(nullable id)target action:(nullable SEL)action { AppKitPlaceholder(__func__); }
- (void)setTitleCell:(null_unspecified NSCell *)cell { AppKitPlaceholder(__func__); }
- (null_unspecified id)titleCell { AppKitPlaceholder(__func__); }
- (void)setTitleColor:(null_unspecified NSColor *)newColor { AppKitPlaceholder(__func__); }
- (null_unspecified NSColor *)titleColor { AppKitPlaceholder(__func__); }
- (void)setTitleFont:(null_unspecified NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (null_unspecified NSFont *)titleFont { AppKitPlaceholder(__func__); }
- (null_unspecified NSString *)title { AppKitPlaceholder(__func__); }
- (void)setTitle:(null_unspecified NSString *)string { AppKitPlaceholder(__func__); }
- (void)setKnobThickness:(CGFloat)thickness { AppKitPlaceholder(__func__); }
- (void)setImage:(null_unspecified NSImage *)backgroundImage { AppKitPlaceholder(__func__); }
- (null_unspecified NSImage *)image { AppKitPlaceholder(__func__); }
@end

@implementation NSSliderCell (AppKitPlaceholders)
- (BOOL)isVertical { AppKitPlaceholder(__func__); }
- (NSInteger)numberOfTickMarks { AppKitPlaceholder(__func__); }
- (void)setNumberOfTickMarks:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSTickMarkPosition)tickMarkPosition { AppKitPlaceholder(__func__); }
- (void)setTickMarkPosition:(NSTickMarkPosition)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsTickMarkValuesOnly { AppKitPlaceholder(__func__); }
- (void)setAllowsTickMarkValuesOnly:(BOOL)value { AppKitPlaceholder(__func__); }
- (double)tickMarkValueAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)rectOfTickMarkAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)indexOfTickMarkAtPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (double)closestTickMarkValueToValue:(double)value { AppKitPlaceholder(__func__); }
- (void)drawTickMarks { AppKitPlaceholder(__func__); }
- (void)setTitleCell:(null_unspecified NSCell *)cell { AppKitPlaceholder(__func__); }
- (null_unspecified id)titleCell { AppKitPlaceholder(__func__); }
- (void)setTitleColor:(null_unspecified NSColor *)newColor { AppKitPlaceholder(__func__); }
- (null_unspecified NSColor *)titleColor { AppKitPlaceholder(__func__); }
- (void)setTitleFont:(null_unspecified NSFont *)fontObj { AppKitPlaceholder(__func__); }
- (null_unspecified NSFont *)titleFont { AppKitPlaceholder(__func__); }
- (void)setKnobThickness:(CGFloat)thickness { AppKitPlaceholder(__func__); }
@end

@implementation NSSound (AppKitPlaceholders)
+ (null_unspecified NSArray *)soundUnfilteredFileTypes { AppKitPlaceholder(__func__); }
+ (null_unspecified NSArray *)soundUnfilteredPasteboardTypes { AppKitPlaceholder(__func__); }
@end

@implementation NSSpellChecker (AppKitPlaceholders)
- (null_unspecified NSArray *)guessesForWord:(null_unspecified NSString *)word { AppKitPlaceholder(__func__); }
- (void)forgetWord:(null_unspecified NSString *)word { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitView (AppKitPlaceholders)
- (BOOL)arrangesAllSubviews { AppKitPlaceholder(__func__); }
- (void)setArrangesAllSubviews:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSView *> *)arrangedSubviews { AppKitPlaceholder(__func__); }
- (void)addArrangedSubview:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)insertArrangedSubview:(nonnull NSView *)view atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeArrangedSubview:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)setIsPaneSplitter:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)isPaneSplitter { AppKitPlaceholder(__func__); }
@end

@implementation NSSplitViewController (AppKitPlaceholders)
- (void)toggleSidebar:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggleInspector:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSStackView (AppKitPlaceholders)
- (void)addView:(nonnull NSView *)view inGravity:(NSStackViewGravity)gravity { AppKitPlaceholder(__func__); }
- (void)insertView:(nonnull NSView *)view atIndex:(NSUInteger)index inGravity:(NSStackViewGravity)gravity { AppKitPlaceholder(__func__); }
- (void)removeView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (nonnull NSArray<__kindof NSView *> *)viewsInGravity:(NSStackViewGravity)gravity { AppKitPlaceholder(__func__); }
- (void)setViews:(nonnull NSArray<NSView *> *)views inGravity:(NSStackViewGravity)gravity { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSView *> *)views { AppKitPlaceholder(__func__); }
- (BOOL)hasEqualSpacing { AppKitPlaceholder(__func__); }
- (void)setHasEqualSpacing:(BOOL)value { AppKitPlaceholder(__func__); }
@end

@implementation NSStatusItem (AppKitPlaceholders)
- (SEL)doubleAction { AppKitPlaceholder(__func__); }
- (void)setDoubleAction:(SEL)value { AppKitPlaceholder(__func__); }
- (NSString *)title { AppKitPlaceholder(__func__); }
- (void)setTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAttributedString *)attributedTitle { AppKitPlaceholder(__func__); }
- (void)setAttributedTitle:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (NSImage *)image { AppKitPlaceholder(__func__); }
- (void)setImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSImage *)alternateImage { AppKitPlaceholder(__func__); }
- (void)setAlternateImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (BOOL)isEnabled { AppKitPlaceholder(__func__); }
- (void)setEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)highlightMode { AppKitPlaceholder(__func__); }
- (void)setHighlightMode:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSString *)toolTip { AppKitPlaceholder(__func__); }
- (void)setToolTip:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSInteger)sendActionOn:(NSEventMask)mask { AppKitPlaceholder(__func__); }
- (void)drawStatusBarBackgroundInRect:(NSRect)rect withHighlight:(BOOL)highlight { AppKitPlaceholder(__func__); }
- (void)popUpStatusItemMenu:(nonnull NSMenu *)menu { AppKitPlaceholder(__func__); }
@end

@implementation NSString (AppKitPlaceholders)
- (void)drawWithRect:(CGRect)rect options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey,id> *)attributes context:(nullable NSStringDrawingContext *)context { AppKitPlaceholder(__func__); }
- (CGRect)boundingRectWithSize:(CGSize)size options:(NSStringDrawingOptions)options attributes:(nullable NSDictionary<NSAttributedStringKey,id> *)attributes context:(nullable NSStringDrawingContext *)context { AppKitPlaceholder(__func__); }
@end

@implementation NSTableColumn (AppKitPlaceholders)
- (void)setResizable:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)isResizable { AppKitPlaceholder(__func__); }
- (id)dataCell { AppKitPlaceholder(__func__); }
- (void)setDataCell:(id)value { AppKitPlaceholder(__func__); }
- (nonnull id)dataCellForRow:(NSInteger)row { AppKitPlaceholder(__func__); }
@end

@implementation NSTableView (AppKitPlaceholders)
- (void)setDrawsGrid:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)drawsGrid { AppKitPlaceholder(__func__); }
- (void)selectColumn:(NSInteger)column byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
- (void)selectRow:(NSInteger)row byExtendingSelection:(BOOL)extend { AppKitPlaceholder(__func__); }
- (nonnull NSEnumerator *)selectedColumnEnumerator { AppKitPlaceholder(__func__); }
- (nonnull NSEnumerator *)selectedRowEnumerator { AppKitPlaceholder(__func__); }
- (nullable NSImage *)dragImageForRows:(nonnull NSArray *)dragRows event:(nonnull NSEvent *)dragEvent dragImageOffset:(nonnull NSPointPointer)dragImageOffset { AppKitPlaceholder(__func__); }
- (void)setAutoresizesAllColumnsToFit:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)autoresizesAllColumnsToFit { AppKitPlaceholder(__func__); }
- (NSRange)columnsInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (nullable NSCell *)preparedCellAtColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (BOOL)textShouldBeginEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (BOOL)textShouldEndEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (void)textDidBeginEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidEndEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidChange:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (BOOL)shouldFocusCell:(nonnull NSCell *)cell atColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSInteger)focusedColumn { AppKitPlaceholder(__func__); }
- (void)setFocusedColumn:(NSInteger)focusedColumn { AppKitPlaceholder(__func__); }
- (void)performClickOnCellAtColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
@end

@implementation NSTextAttachment (AppKitPlaceholders)
- (nonnull instancetype)initWithData:(nullable NSData *)contentData ofType:(nullable NSString *)uti { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithFileWrapper:(nullable NSFileWrapper *)fileWrapper { AppKitPlaceholder(__func__); }
- (NSData *)contents { AppKitPlaceholder(__func__); }
- (void)setContents:(NSData *)value { AppKitPlaceholder(__func__); }
- (NSString *)fileType { AppKitPlaceholder(__func__); }
- (void)setFileType:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSFileWrapper *)fileWrapper { AppKitPlaceholder(__func__); }
- (void)setFileWrapper:(NSFileWrapper *)value { AppKitPlaceholder(__func__); }
- (id<NSTextAttachmentCell>)attachmentCell { AppKitPlaceholder(__func__); }
- (void)setAttachmentCell:(id<NSTextAttachmentCell>)value { AppKitPlaceholder(__func__); }
- (CGFloat)lineLayoutPadding { AppKitPlaceholder(__func__); }
- (void)setLineLayoutPadding:(CGFloat)value { AppKitPlaceholder(__func__); }
+ (nullable Class)textAttachmentViewProviderClassForFileType:(nonnull NSString *)fileType { AppKitPlaceholder(__func__); }
+ (void)registerTextAttachmentViewProviderClass:(nonnull Class)textAttachmentViewProviderClass forFileType:(nonnull NSString *)fileType { AppKitPlaceholder(__func__); }
- (BOOL)allowsTextAttachmentView { AppKitPlaceholder(__func__); }
- (void)setAllowsTextAttachmentView:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)usesTextAttachmentView { AppKitPlaceholder(__func__); }
@end

@implementation NSTextContainer (AppKitPlaceholders)
- (NSLayoutManager *)layoutManager { AppKitPlaceholder(__func__); }
- (void)setLayoutManager:(NSLayoutManager *)value { AppKitPlaceholder(__func__); }
- (void)replaceLayoutManager:(nonnull NSLayoutManager *)newLayoutManager __attribute__((swift_name("replaceLayoutManager(_:)"))) { AppKitPlaceholder(__func__); }
- (nonnull instancetype)initWithContainerSize:(NSSize)aContainerSize { AppKitPlaceholder(__func__); }
- (NSSize)containerSize { AppKitPlaceholder(__func__); }
- (void)setContainerSize:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSRect)lineFragmentRectForProposedRect:(NSRect)proposedRect sweepDirection:(NSLineSweepDirection)sweepDirection movementDirection:(NSLineMovementDirection)movementDirection remainingRect:(nullable NSRectPointer)remainingRect { AppKitPlaceholder(__func__); }
- (BOOL)containsPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
@end

@implementation NSTextField (AppKitPlaceholders)
- (NSAttributedString *)placeholderAttributedString { AppKitPlaceholder(__func__); }
- (void)setPlaceholderAttributedString:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (BOOL)textShouldBeginEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (BOOL)textShouldEndEditing:(nonnull NSText *)textObject { AppKitPlaceholder(__func__); }
- (void)textDidBeginEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidEndEditing:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (void)textDidChange:(nonnull NSNotification *)notification { AppKitPlaceholder(__func__); }
- (NSControlBorderShape)borderShape { AppKitPlaceholder(__func__); }
- (void)setBorderShape:(NSControlBorderShape)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsDefaultTighteningForTruncation { AppKitPlaceholder(__func__); }
- (void)setAllowsDefaultTighteningForTruncation:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSLineBreakStrategy)lineBreakStrategy { AppKitPlaceholder(__func__); }
- (void)setLineBreakStrategy:(NSLineBreakStrategy)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsWritingTools { AppKitPlaceholder(__func__); }
- (void)setAllowsWritingTools:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsWritingToolsAffordance { AppKitPlaceholder(__func__); }
- (void)setAllowsWritingToolsAffordance:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)placeholderStrings { AppKitPlaceholder(__func__); }
- (void)setPlaceholderStrings:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)placeholderAttributedStrings { AppKitPlaceholder(__func__); }
- (void)setPlaceholderAttributedStrings:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)resolvesNaturalAlignmentWithBaseWritingDirection { AppKitPlaceholder(__func__); }
- (void)setResolvesNaturalAlignmentWithBaseWritingDirection:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticTextCompletionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticTextCompletionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsCharacterPickerTouchBarItem { AppKitPlaceholder(__func__); }
- (void)setAllowsCharacterPickerTouchBarItem:(BOOL)value { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)labelWithAttributedString:(nonnull NSAttributedString *)attributedStringValue { AppKitPlaceholder(__func__); }
- (BOOL)allowsEditingTextAttributes { AppKitPlaceholder(__func__); }
- (void)setAllowsEditingTextAttributes:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)importsGraphics { AppKitPlaceholder(__func__); }
- (void)setImportsGraphics:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)setTitleWithMnemonic:(null_unspecified NSString *)stringWithAmpersand { AppKitPlaceholder(__func__); }
@end

@implementation NSTextFieldCell (AppKitPlaceholders)
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull NSText *)setUpFieldEditorAttributes:(nonnull NSText *)textObj { AppKitPlaceholder(__func__); }
- (NSAttributedString *)placeholderAttributedString { AppKitPlaceholder(__func__); }
- (void)setPlaceholderAttributedString:(NSAttributedString *)value { AppKitPlaceholder(__func__); }
- (void)setWantsNotificationForMarkedText:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)allowedInputSourceLocales { AppKitPlaceholder(__func__); }
- (void)setAllowedInputSourceLocales:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSTextStorage (AppKitPlaceholders)
- (NSArray<NSLayoutManager *> *)layoutManagers { AppKitPlaceholder(__func__); }
- (void)addLayoutManager:(nonnull NSLayoutManager *)aLayoutManager { AppKitPlaceholder(__func__); }
- (void)removeLayoutManager:(nonnull NSLayoutManager *)aLayoutManager { AppKitPlaceholder(__func__); }
- (NSArray<NSTextStorage *> *)attributeRuns { AppKitPlaceholder(__func__); }
- (void)setAttributeRuns:(NSArray<NSTextStorage *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSTextStorage *> *)paragraphs { AppKitPlaceholder(__func__); }
- (void)setParagraphs:(NSArray<NSTextStorage *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSTextStorage *> *)words { AppKitPlaceholder(__func__); }
- (void)setWords:(NSArray<NSTextStorage *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSTextStorage *> *)characters { AppKitPlaceholder(__func__); }
- (void)setCharacters:(NSArray<NSTextStorage *> *)value { AppKitPlaceholder(__func__); }
- (NSFont *)font { AppKitPlaceholder(__func__); }
- (void)setFont:(NSFont *)value { AppKitPlaceholder(__func__); }
- (NSColor *)foregroundColor { AppKitPlaceholder(__func__); }
- (void)setForegroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSTextTab (AppKitPlaceholders)
- (nonnull instancetype)initWithType:(NSTextTabType)type location:(CGFloat)loc { AppKitPlaceholder(__func__); }
- (NSTextTabType)tabStopType { AppKitPlaceholder(__func__); }
@end

@implementation NSTextView (AppKitPlaceholders)
- (void)complete:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSRange)rangeForUserCompletion { AppKitPlaceholder(__func__); }
- (nullable NSArray<NSString *> *)completionsForPartialWordRange:(NSRange)charRange indexOfSelectedItem:(nonnull NSInteger *)index { AppKitPlaceholder(__func__); }
- (void)insertCompletion:(nonnull NSString *)word forPartialWordRange:(NSRange)charRange movement:(NSInteger)movement isFinal:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSArray<NSPasteboardType> *)writablePasteboardTypes { AppKitPlaceholder(__func__); }
- (BOOL)writeSelectionToPasteboard:(nonnull NSPasteboard *)pboard type:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (BOOL)writeSelectionToPasteboard:(nonnull NSPasteboard *)pboard types:(nonnull NSArray<NSPasteboardType> *)types { AppKitPlaceholder(__func__); }
- (NSArray<NSPasteboardType> *)readablePasteboardTypes { AppKitPlaceholder(__func__); }
- (nullable NSPasteboardType)preferredPasteboardTypeFromArray:(nonnull NSArray<NSPasteboardType> *)availableTypes restrictedToTypesFromArray:(nullable NSArray<NSPasteboardType> *)allowedTypes { AppKitPlaceholder(__func__); }
- (BOOL)readSelectionFromPasteboard:(nonnull NSPasteboard *)pboard type:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (BOOL)readSelectionFromPasteboard:(nonnull NSPasteboard *)pboard { AppKitPlaceholder(__func__); }
+ (void)registerForServices { AppKitPlaceholder(__func__); }
- (void)pasteAsPlainText:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)pasteAsRichText:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)dragSelectionWithEvent:(nonnull NSEvent *)event offset:(NSSize)mouseOffset slideBack:(BOOL)slideBack { AppKitPlaceholder(__func__); }
- (nullable NSImage *)dragImageForSelectionWithEvent:(nonnull NSEvent *)event origin:(nullable NSPointPointer)origin { AppKitPlaceholder(__func__); }
- (NSArray<NSPasteboardType> *)acceptableDragTypes { AppKitPlaceholder(__func__); }
- (NSDragOperation)dragOperationForDraggingInfo:(nonnull id<NSDraggingInfo>)dragInfo type:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (void)cleanUpAfterDragOperation { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)selectedRanges { AppKitPlaceholder(__func__); }
- (void)setSelectedRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (void)setSelectedRanges:(nonnull NSArray<NSValue *> *)ranges affinity:(NSSelectionAffinity)affinity stillSelecting:(BOOL)stillSelectingFlag { AppKitPlaceholder(__func__); }
- (void)setSelectedRange:(NSRange)charRange affinity:(NSSelectionAffinity)affinity stillSelecting:(BOOL)stillSelectingFlag { AppKitPlaceholder(__func__); }
- (NSSelectionAffinity)selectionAffinity { AppKitPlaceholder(__func__); }
- (NSSelectionGranularity)selectionGranularity { AppKitPlaceholder(__func__); }
- (void)setSelectionGranularity:(NSSelectionGranularity)value { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAttributedStringKey,id> *)selectedTextAttributes { AppKitPlaceholder(__func__); }
- (void)setSelectedTextAttributes:(NSDictionary<NSAttributedStringKey,id> *)value { AppKitPlaceholder(__func__); }
- (NSColor *)insertionPointColor { AppKitPlaceholder(__func__); }
- (void)setInsertionPointColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (void)updateInsertionPointStateAndRestartTimer:(BOOL)restartFlag { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAttributedStringKey,id> *)markedTextAttributes { AppKitPlaceholder(__func__); }
- (void)setMarkedTextAttributes:(NSDictionary<NSAttributedStringKey,id> *)value { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAttributedStringKey,id> *)linkTextAttributes { AppKitPlaceholder(__func__); }
- (void)setLinkTextAttributes:(NSDictionary<NSAttributedStringKey,id> *)value { AppKitPlaceholder(__func__); }
- (BOOL)displaysLinkToolTips { AppKitPlaceholder(__func__); }
- (void)setDisplaysLinkToolTips:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)acceptsGlyphInfo { AppKitPlaceholder(__func__); }
- (void)setAcceptsGlyphInfo:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)usesRuler { AppKitPlaceholder(__func__); }
- (void)setUsesRuler:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)usesInspectorBar { AppKitPlaceholder(__func__); }
- (void)setUsesInspectorBar:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isContinuousSpellCheckingEnabled { AppKitPlaceholder(__func__); }
- (void)setContinuousSpellCheckingEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleContinuousSpellChecking:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSInteger)spellCheckerDocumentTag { AppKitPlaceholder(__func__); }
- (BOOL)isGrammarCheckingEnabled { AppKitPlaceholder(__func__); }
- (void)setGrammarCheckingEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleGrammarChecking:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)setSpellingState:(NSInteger)value range:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAttributedStringKey,id> *)typingAttributes { AppKitPlaceholder(__func__); }
- (void)setTypingAttributes:(NSDictionary<NSAttributedStringKey,id> *)value { AppKitPlaceholder(__func__); }
- (BOOL)shouldChangeTextInRanges:(nonnull NSArray<NSValue *> *)affectedRanges replacementStrings:(nullable NSArray<NSString *> *)replacementStrings { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)rangesForUserTextChange { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)rangesForUserCharacterAttributeChange { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)rangesForUserParagraphAttributeChange { AppKitPlaceholder(__func__); }
- (BOOL)shouldChangeTextInRange:(NSRange)affectedCharRange replacementString:(nullable NSString *)replacementString { AppKitPlaceholder(__func__); }
- (void)didChangeText { AppKitPlaceholder(__func__); }
- (NSRange)rangeForUserTextChange { AppKitPlaceholder(__func__); }
- (NSRange)rangeForUserCharacterAttributeChange { AppKitPlaceholder(__func__); }
- (NSRange)rangeForUserParagraphAttributeChange { AppKitPlaceholder(__func__); }
- (BOOL)allowsDocumentBackgroundColorChange { AppKitPlaceholder(__func__); }
- (void)setAllowsDocumentBackgroundColorChange:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSParagraphStyle *)defaultParagraphStyle { AppKitPlaceholder(__func__); }
- (void)setDefaultParagraphStyle:(NSParagraphStyle *)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsUndo { AppKitPlaceholder(__func__); }
- (void)setAllowsUndo:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)breakUndoCoalescing { AppKitPlaceholder(__func__); }
- (BOOL)isCoalescingUndo { AppKitPlaceholder(__func__); }
- (BOOL)allowsImageEditing { AppKitPlaceholder(__func__); }
- (void)setAllowsImageEditing:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)showFindIndicatorForRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (BOOL)usesRolloverButtonForSelection { AppKitPlaceholder(__func__); }
- (void)setUsesRolloverButtonForSelection:(BOOL)value { AppKitPlaceholder(__func__); }
- (id<NSTextViewDelegate>)delegate { AppKitPlaceholder(__func__); }
- (void)setDelegate:(id<NSTextViewDelegate>)value { AppKitPlaceholder(__func__); }
- (BOOL)isEditable { AppKitPlaceholder(__func__); }
- (void)setEditable:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isSelectable { AppKitPlaceholder(__func__); }
- (void)setSelectable:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isRichText { AppKitPlaceholder(__func__); }
- (void)setRichText:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)importsGraphics { AppKitPlaceholder(__func__); }
- (void)setImportsGraphics:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)drawsBackground { AppKitPlaceholder(__func__); }
- (void)setDrawsBackground:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSColor *)backgroundColor { AppKitPlaceholder(__func__); }
- (void)setBackgroundColor:(NSColor *)value { AppKitPlaceholder(__func__); }
- (BOOL)isFieldEditor { AppKitPlaceholder(__func__); }
- (void)setFieldEditor:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)usesFontPanel { AppKitPlaceholder(__func__); }
- (void)setUsesFontPanel:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isRulerVisible { AppKitPlaceholder(__func__); }
- (void)setRulerVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)setSelectedRange:(NSRange)charRange { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)allowedInputSourceLocales { AppKitPlaceholder(__func__); }
- (void)setAllowedInputSourceLocales:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)isWritingToolsActive { AppKitPlaceholder(__func__); }
- (NSWritingToolsBehavior)writingToolsBehavior { AppKitPlaceholder(__func__); }
- (void)setWritingToolsBehavior:(NSWritingToolsBehavior)value { AppKitPlaceholder(__func__); }
- (NSWritingToolsResultOptions)allowedWritingToolsResultOptions { AppKitPlaceholder(__func__); }
- (void)setAllowedWritingToolsResultOptions:(NSWritingToolsResultOptions)value { AppKitPlaceholder(__func__); }
- (BOOL)smartInsertDeleteEnabled { AppKitPlaceholder(__func__); }
- (void)setSmartInsertDeleteEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRange)smartDeleteRangeForProposedRange:(NSRange)proposedCharRange { AppKitPlaceholder(__func__); }
- (void)toggleSmartInsertDelete:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)smartInsertForString:(nonnull NSString *)pasteString replacingRange:(NSRange)charRangeToReplace beforeString:(NSString * _Nullable __autoreleasing * _Nullable)beforeString afterString:(NSString * _Nullable __autoreleasing * _Nullable)afterString { AppKitPlaceholder(__func__); }
- (nullable NSString *)smartInsertBeforeStringForString:(nonnull NSString *)pasteString replacingRange:(NSRange)charRangeToReplace { AppKitPlaceholder(__func__); }
- (nullable NSString *)smartInsertAfterStringForString:(nonnull NSString *)pasteString replacingRange:(NSRange)charRangeToReplace { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticQuoteSubstitutionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticQuoteSubstitutionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticQuoteSubstitution:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticLinkDetectionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticLinkDetectionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticLinkDetection:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticDataDetectionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticDataDetectionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticDataDetection:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticDashSubstitutionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticDashSubstitutionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticDashSubstitution:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticTextReplacementEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticTextReplacementEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticTextReplacement:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticSpellingCorrectionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticSpellingCorrectionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticSpellingCorrection:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSTextCheckingTypes)enabledTextCheckingTypes { AppKitPlaceholder(__func__); }
- (void)setEnabledTextCheckingTypes:(NSTextCheckingTypes)value { AppKitPlaceholder(__func__); }
- (void)checkTextInRange:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nonnull NSDictionary<NSTextCheckingOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (void)handleTextCheckingResults:(nonnull NSArray<NSTextCheckingResult *> *)results forRange:(NSRange)range types:(NSTextCheckingTypes)checkingTypes options:(nonnull NSDictionary<NSTextCheckingOptionKey,id> *)options orthography:(nonnull NSOrthography *)orthography wordCount:(NSInteger)wordCount { AppKitPlaceholder(__func__); }
- (void)orderFrontSubstitutionsPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)checkTextInSelection:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)checkTextInDocument:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)usesFindPanel { AppKitPlaceholder(__func__); }
- (void)setUsesFindPanel:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)usesFindBar { AppKitPlaceholder(__func__); }
- (void)setUsesFindBar:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isIncrementalSearchingEnabled { AppKitPlaceholder(__func__); }
- (void)setIncrementalSearchingEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSTextInputTraitType)inlinePredictionType { AppKitPlaceholder(__func__); }
- (void)setInlinePredictionType:(NSTextInputTraitType)value { AppKitPlaceholder(__func__); }
- (NSTextInputTraitType)mathExpressionCompletionType { AppKitPlaceholder(__func__); }
- (void)setMathExpressionCompletionType:(NSTextInputTraitType)value { AppKitPlaceholder(__func__); }
- (void)registerTextAttachmentViewProviderReusePolicy:(NSTextAttachmentViewProviderReusePolicy)policy forTextAttachmentViewProviderType:(nonnull Class)viewProviderType { AppKitPlaceholder(__func__); }
- (void)textViewportLayoutController:(nonnull NSTextViewportLayoutController *)textViewportLayoutController configureRenderingSurfaceForTextLayoutFragment:(nonnull NSTextLayoutFragment *)textLayoutFragment { AppKitPlaceholder(__func__); }
- (CGRect)viewportBoundsForTextViewportLayoutController:(nonnull NSTextViewportLayoutController *)textViewportLayoutController { AppKitPlaceholder(__func__); }
- (void)textViewportLayoutControllerWillLayout:(nonnull NSTextViewportLayoutController *)textViewportLayoutController { AppKitPlaceholder(__func__); }
- (void)textViewportLayoutControllerDidLayout:(nonnull NSTextViewportLayoutController *)textViewportLayoutController { AppKitPlaceholder(__func__); }
- (void)textViewportLayoutControllerReceivedSetNeedsLayout:(nonnull NSTextViewportLayoutController *)textViewportLayoutController { AppKitPlaceholder(__func__); }
- (void)toggleQuickLookPreviewPanel:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nonnull NSArray<id<QLPreviewItem>> *)quickLookPreviewableItemsInRanges:(nonnull NSArray<NSValue *> *)ranges { AppKitPlaceholder(__func__); }
- (void)updateQuickLookPreviewPanel { AppKitPlaceholder(__func__); }
- (void)orderFrontSharingServicePicker:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)isAutomaticTextCompletionEnabled { AppKitPlaceholder(__func__); }
- (void)setAutomaticTextCompletionEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)toggleAutomaticTextCompletion:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)allowsCharacterPickerTouchBarItem { AppKitPlaceholder(__func__); }
- (void)setAllowsCharacterPickerTouchBarItem:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)updateTouchBarItemIdentifiers { AppKitPlaceholder(__func__); }
- (void)updateTextTouchBarItems { AppKitPlaceholder(__func__); }
- (void)updateCandidates { AppKitPlaceholder(__func__); }
- (NSCandidateListTouchBarItem *)candidateListTouchBarItem { AppKitPlaceholder(__func__); }
+ (nonnull NSScrollView *)scrollableTextView { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)fieldEditor { AppKitPlaceholder(__func__); }
+ (nonnull NSScrollView *)scrollableDocumentContentTextView { AppKitPlaceholder(__func__); }
+ (nonnull NSScrollView *)scrollablePlainDocumentContentTextView { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAttributedStringKey,id> *)textHighlightAttributes { AppKitPlaceholder(__func__); }
- (void)setTextHighlightAttributes:(NSDictionary<NSAttributedStringKey,id> *)value { AppKitPlaceholder(__func__); }
- (void)drawTextHighlightBackgroundForTextRange:(nonnull NSTextRange *)textRange origin:(NSPoint)origin { AppKitPlaceholder(__func__); }
- (void)highlight:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggleBaseWritingDirection:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSToolbar (AppKitPlaceholders)
- (NSToolbarSizeMode)sizeMode { AppKitPlaceholder(__func__); }
- (void)setSizeMode:(NSToolbarSizeMode)value { AppKitPlaceholder(__func__); }
- (NSToolbarItemIdentifier)centeredItemIdentifier { AppKitPlaceholder(__func__); }
- (void)setCenteredItemIdentifier:(NSToolbarItemIdentifier)value { AppKitPlaceholder(__func__); }
- (NSView *)fullScreenAccessoryView { AppKitPlaceholder(__func__); }
- (void)setFullScreenAccessoryView:(NSView *)value { AppKitPlaceholder(__func__); }
- (CGFloat)fullScreenAccessoryViewMinHeight { AppKitPlaceholder(__func__); }
- (void)setFullScreenAccessoryViewMinHeight:(CGFloat)value { AppKitPlaceholder(__func__); }
- (CGFloat)fullScreenAccessoryViewMaxHeight { AppKitPlaceholder(__func__); }
- (void)setFullScreenAccessoryViewMaxHeight:(CGFloat)value { AppKitPlaceholder(__func__); }
- (BOOL)showsBaselineSeparator { AppKitPlaceholder(__func__); }
- (void)setShowsBaselineSeparator:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSDictionary<NSString *,id> *)configurationDictionary { AppKitPlaceholder(__func__); }
- (void)setConfigurationFromDictionary:(nonnull NSDictionary<NSString *,id> *)configDict { AppKitPlaceholder(__func__); }
@end

@implementation NSTouch (AppKitPlaceholders)
- (NSTouchType)type { AppKitPlaceholder(__func__); }
- (NSPoint)locationInView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (NSPoint)previousLocationInView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
@end

@implementation NSTypesetter (AppKitPlaceholders)
- (void)willSetLineFragmentRect:(nonnull NSRectPointer)lineRect forGlyphRange:(NSRange)glyphRange usedRect:(nonnull NSRectPointer)usedRect baselineOffset:(nonnull CGFloat *)baselineOffset { AppKitPlaceholder(__func__); }
- (BOOL)shouldBreakLineByWordBeforeCharacterAtIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (BOOL)shouldBreakLineByHyphenatingBeforeCharacterAtIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (float)hyphenationFactorForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (UTF32Char)hyphenCharacterForGlyphAtIndex:(NSUInteger)glyphIndex { AppKitPlaceholder(__func__); }
- (NSRect)boundingBoxForControlGlyphAtIndex:(NSUInteger)glyphIndex forTextContainer:(nonnull NSTextContainer *)textContainer proposedLineFragment:(NSRect)proposedRect glyphPosition:(NSPoint)glyphPosition characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (NSRange)characterRangeForGlyphRange:(NSRange)glyphRange actualGlyphRange:(nullable NSRangePointer)actualGlyphRange { AppKitPlaceholder(__func__); }
- (NSRange)glyphRangeForCharacterRange:(NSRange)charRange actualCharacterRange:(nullable NSRangePointer)actualCharRange { AppKitPlaceholder(__func__); }
- (void)getLineFragmentRect:(null_unspecified NSRectPointer)lineFragmentRect usedRect:(null_unspecified NSRectPointer)lineFragmentUsedRect remainingRect:(null_unspecified NSRectPointer)remainingRect forStartingGlyphAtIndex:(NSUInteger)startingGlyphIndex proposedRect:(NSRect)proposedRect lineSpacing:(CGFloat)lineSpacing paragraphSpacingBefore:(CGFloat)paragraphSpacingBefore paragraphSpacingAfter:(CGFloat)paragraphSpacingAfter { AppKitPlaceholder(__func__); }
- (void)setLineFragmentRect:(NSRect)fragmentRect forGlyphRange:(NSRange)glyphRange usedRect:(NSRect)usedRect baselineOffset:(CGFloat)baselineOffset { AppKitPlaceholder(__func__); }
- (void)setNotShownAttribute:(BOOL)flag forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setDrawsOutsideLineFragment:(BOOL)flag forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setLocation:(NSPoint)location withAdvancements:(null_unspecified const CGFloat *)advancements forStartOfGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setAttachmentSize:(NSSize)attachmentSize forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (void)setBidiLevels:(null_unspecified const uint8_t *)levels forGlyphRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
- (NSTypesetterControlCharacterAction)actionForControlCharacterAtIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (NSUInteger)getGlyphsInRange:(NSRange)glyphsRange glyphs:(null_unspecified NSGlyph *)glyphBuffer characterIndexes:(null_unspecified NSUInteger *)charIndexBuffer glyphInscriptions:(null_unspecified NSGlyphInscription *)inscribeBuffer elasticBits:(null_unspecified BOOL *)elasticBuffer bidiLevels:(null_unspecified unsigned char *)bidiLevelBuffer { AppKitPlaceholder(__func__); }
- (void)substituteGlyphsInRange:(NSRange)glyphRange withGlyphs:(null_unspecified NSGlyph *)glyphs { AppKitPlaceholder(__func__); }
- (void)insertGlyph:(NSGlyph)glyph atGlyphIndex:(NSUInteger)glyphIndex characterIndex:(NSUInteger)characterIndex { AppKitPlaceholder(__func__); }
- (void)deleteGlyphsInRange:(NSRange)glyphRange { AppKitPlaceholder(__func__); }
@end

@implementation NSURL (AppKitPlaceholders)
+ (nullable NSURL *)URLFromPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
- (void)writeToPasteboard:(nonnull NSPasteboard *)pasteBoard { AppKitPlaceholder(__func__); }
@end

@implementation NSView (AppKitPlaceholders)
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSView *)opaqueAncestor { AppKitPlaceholder(__func__); }
- (void)getRectsBeingDrawn:(const NSRect * _Nullable * _Nullable)rects count:(nullable NSInteger *)count { AppKitPlaceholder(__func__); }
- (BOOL)wantsDefaultClipping { AppKitPlaceholder(__func__); }
- (void)viewDidHide { AppKitPlaceholder(__func__); }
- (void)viewDidUnhide { AppKitPlaceholder(__func__); }
- (void)sortSubviewsUsingFunction:(nonnull NSComparisonResult (*)(__kindof NSView * _Nonnull __strong, __kindof NSView * _Nonnull __strong, void * _Nullable))compare context:(nullable void *)context { AppKitPlaceholder(__func__); }
- (void)removeFromSuperviewWithoutNeedingDisplay { AppKitPlaceholder(__func__); }
- (void)viewDidChangeBackingProperties { AppKitPlaceholder(__func__); }
- (BOOL)postsFrameChangedNotifications { AppKitPlaceholder(__func__); }
- (void)setPostsFrameChangedNotifications:(BOOL)value { AppKitPlaceholder(__func__); }
- (CGFloat)frameCenterRotation { AppKitPlaceholder(__func__); }
- (void)setFrameCenterRotation:(CGFloat)value { AppKitPlaceholder(__func__); }
- (NSRect)backingAlignedRect:(NSRect)rect options:(NSAlignmentOptions)options { AppKitPlaceholder(__func__); }
- (NSRect)centerScanRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointToBacking:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointFromBacking:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)convertSizeToBacking:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSSize)convertSizeFromBacking:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSRect)convertRectToBacking:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)convertRectFromBacking:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointToLayer:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointFromLayer:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)convertSizeToLayer:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSSize)convertSizeFromLayer:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSRect)convertRectToLayer:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)convertRectFromLayer:(NSRect)rect { AppKitPlaceholder(__func__); }
- (BOOL)canDrawConcurrently { AppKitPlaceholder(__func__); }
- (void)setCanDrawConcurrently:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)lockFocusIfCanDraw { AppKitPlaceholder(__func__); }
- (BOOL)lockFocusIfCanDrawInContext:(nonnull NSGraphicsContext *)context { AppKitPlaceholder(__func__); }
+ (NSView *)focusView { AppKitPlaceholder(__func__); }
- (void)displayIfNeededIgnoringOpacity { AppKitPlaceholder(__func__); }
- (void)displayRectIgnoringOpacity:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)displayIfNeededInRectIgnoringOpacity:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)displayRectIgnoringOpacity:(NSRect)rect inContext:(nonnull NSGraphicsContext *)context { AppKitPlaceholder(__func__); }
- (void)scrollPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (BOOL)scrollRectToVisible:(NSRect)rect { AppKitPlaceholder(__func__); }
- (BOOL)autoscroll:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (NSRect)adjustScroll:(NSRect)newVisible { AppKitPlaceholder(__func__); }
- (void)scrollRect:(NSRect)rect by:(NSSize)delta { AppKitPlaceholder(__func__); }
- (void)translateRectsNeedingDisplayInRect:(NSRect)clipRect by:(NSSize)delta { AppKitPlaceholder(__func__); }
- (BOOL)shouldDelayWindowOrderingForEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (BOOL)needsPanelToBecomeKey { AppKitPlaceholder(__func__); }
- (BOOL)mouseDownCanMoveWindow { AppKitPlaceholder(__func__); }
- (BOOL)acceptsTouchEvents { AppKitPlaceholder(__func__); }
- (void)setAcceptsTouchEvents:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)wantsRestingTouches { AppKitPlaceholder(__func__); }
- (void)setWantsRestingTouches:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSViewLayerContentsRedrawPolicy)layerContentsRedrawPolicy { AppKitPlaceholder(__func__); }
- (void)setLayerContentsRedrawPolicy:(NSViewLayerContentsRedrawPolicy)value { AppKitPlaceholder(__func__); }
- (NSViewLayerContentsPlacement)layerContentsPlacement { AppKitPlaceholder(__func__); }
- (void)setLayerContentsPlacement:(NSViewLayerContentsPlacement)value { AppKitPlaceholder(__func__); }
- (BOOL)wantsUpdateLayer { AppKitPlaceholder(__func__); }
- (void)updateLayer { AppKitPlaceholder(__func__); }
- (BOOL)canDrawSubviewsIntoLayer { AppKitPlaceholder(__func__); }
- (void)setCanDrawSubviewsIntoLayer:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)layerUsesCoreImageFilters { AppKitPlaceholder(__func__); }
- (void)setLayerUsesCoreImageFilters:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<__kindof CIFilter *> *)backgroundFilters { AppKitPlaceholder(__func__); }
- (void)setBackgroundFilters:(NSArray<__kindof CIFilter *> *)value { AppKitPlaceholder(__func__); }
- (CIFilter *)compositingFilter { AppKitPlaceholder(__func__); }
- (void)setCompositingFilter:(CIFilter *)value { AppKitPlaceholder(__func__); }
- (NSArray<__kindof CIFilter *> *)contentFilters { AppKitPlaceholder(__func__); }
- (void)setContentFilters:(NSArray<__kindof CIFilter *> *)value { AppKitPlaceholder(__func__); }
- (NSShadow *)shadow { AppKitPlaceholder(__func__); }
- (void)setShadow:(NSShadow *)value { AppKitPlaceholder(__func__); }
- (BOOL)clipsToBounds { AppKitPlaceholder(__func__); }
- (void)setClipsToBounds:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)postsBoundsChangedNotifications { AppKitPlaceholder(__func__); }
- (void)setPostsBoundsChangedNotifications:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSScrollView *)enclosingScrollView { AppKitPlaceholder(__func__); }
- (nullable NSMenu *)menuForEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
+ (NSMenu *)defaultMenu { AppKitPlaceholder(__func__); }
- (void)willOpenMenu:(nonnull NSMenu *)menu withEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)didCloseMenu:(nonnull NSMenu *)menu withEvent:(nullable NSEvent *)event { AppKitPlaceholder(__func__); }
- (NSString *)toolTip { AppKitPlaceholder(__func__); }
- (void)setToolTip:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSToolTipTag)addToolTipRect:(NSRect)rect owner:(nonnull id)owner userData:(nullable void *)data { AppKitPlaceholder(__func__); }
- (void)removeToolTip:(NSToolTipTag)tag { AppKitPlaceholder(__func__); }
- (void)removeAllToolTips { AppKitPlaceholder(__func__); }
- (void)viewWillStartLiveResize { AppKitPlaceholder(__func__); }
- (void)viewDidEndLiveResize { AppKitPlaceholder(__func__); }
- (BOOL)inLiveResize { AppKitPlaceholder(__func__); }
- (BOOL)preservesContentDuringLiveResize { AppKitPlaceholder(__func__); }
- (NSRect)rectPreservedDuringLiveResize { AppKitPlaceholder(__func__); }
- (void)getRectsExposedDuringLiveResize:(NSRect[_Nonnull 4])exposedRects count:(nonnull NSInteger *)count { AppKitPlaceholder(__func__); }
- (NSTextInputContext *)inputContext { AppKitPlaceholder(__func__); }
- (NSRect)rectForSmartMagnificationAtPoint:(NSPoint)location inRect:(NSRect)visibleRect { AppKitPlaceholder(__func__); }
- (NSUserInterfaceLayoutDirection)userInterfaceLayoutDirection { AppKitPlaceholder(__func__); }
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)value { AppKitPlaceholder(__func__); }
- (void)prepareForReuse { AppKitPlaceholder(__func__); }
+ (BOOL)isCompatibleWithResponsiveScrolling { AppKitPlaceholder(__func__); }
- (void)prepareContentInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)preparedContentRect { AppKitPlaceholder(__func__); }
- (void)setPreparedContentRect:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsVibrancy { AppKitPlaceholder(__func__); }
- (NSView *)nextKeyView { AppKitPlaceholder(__func__); }
- (void)setNextKeyView:(NSView *)value { AppKitPlaceholder(__func__); }
- (NSView *)previousKeyView { AppKitPlaceholder(__func__); }
- (NSView *)nextValidKeyView { AppKitPlaceholder(__func__); }
- (NSView *)previousValidKeyView { AppKitPlaceholder(__func__); }
- (BOOL)canBecomeKeyView { AppKitPlaceholder(__func__); }
- (void)setKeyboardFocusRingNeedsDisplayInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSFocusRingType)focusRingType { AppKitPlaceholder(__func__); }
- (void)setFocusRingType:(NSFocusRingType)value { AppKitPlaceholder(__func__); }
+ (NSFocusRingType)defaultFocusRingType { AppKitPlaceholder(__func__); }
- (void)drawFocusRingMask { AppKitPlaceholder(__func__); }
- (NSRect)focusRingMaskBounds { AppKitPlaceholder(__func__); }
- (void)noteFocusRingMaskChanged { AppKitPlaceholder(__func__); }
- (void)writeEPSInsideRect:(NSRect)rect toPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSData *)dataWithEPSInsideRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)writePDFInsideRect:(NSRect)rect toPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSData *)dataWithPDFInsideRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)print:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)knowsPageRange:(nonnull NSRangePointer)range { AppKitPlaceholder(__func__); }
- (CGFloat)heightAdjustLimit { AppKitPlaceholder(__func__); }
- (CGFloat)widthAdjustLimit { AppKitPlaceholder(__func__); }
- (void)adjustPageWidthNew:(nonnull CGFloat *)newRight left:(CGFloat)oldLeft right:(CGFloat)oldRight limit:(CGFloat)rightLimit { AppKitPlaceholder(__func__); }
- (void)adjustPageHeightNew:(nonnull CGFloat *)newBottom top:(CGFloat)oldTop bottom:(CGFloat)oldBottom limit:(CGFloat)bottomLimit { AppKitPlaceholder(__func__); }
- (NSRect)rectForPage:(NSInteger)page { AppKitPlaceholder(__func__); }
- (NSPoint)locationOfPrintRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)drawPageBorderWithSize:(NSSize)borderSize { AppKitPlaceholder(__func__); }
- (NSAttributedString *)pageHeader { AppKitPlaceholder(__func__); }
- (NSAttributedString *)pageFooter { AppKitPlaceholder(__func__); }
- (void)drawSheetBorderWithSize:(NSSize)borderSize { AppKitPlaceholder(__func__); }
- (NSString *)printJobTitle { AppKitPlaceholder(__func__); }
- (void)beginDocument { AppKitPlaceholder(__func__); }
- (void)endDocument { AppKitPlaceholder(__func__); }
- (void)beginPageInRect:(NSRect)rect atPlacement:(NSPoint)location { AppKitPlaceholder(__func__); }
- (void)endPage { AppKitPlaceholder(__func__); }
- (nullable NSDraggingSession *)beginDraggingSessionWithItems:(nonnull NSArray<NSDraggingItem *> *)items gesture:(nonnull NSGestureRecognizer *)gesture source:(nonnull id<NSDraggingSource>)source __attribute__((swift_name("beginDraggingSession(items:gesture:source:)"))) { AppKitPlaceholder(__func__); }
- (nonnull NSDraggingSession *)beginDraggingSessionWithItems:(nonnull NSArray<NSDraggingItem *> *)items event:(nonnull NSEvent *)event source:(nonnull id<NSDraggingSource>)source { AppKitPlaceholder(__func__); }
- (NSArray<NSPasteboardType> *)registeredDraggedTypes { AppKitPlaceholder(__func__); }
- (void)registerForDraggedTypes:(nonnull NSArray<NSPasteboardType> *)newTypes { AppKitPlaceholder(__func__); }
- (void)unregisterDraggedTypes { AppKitPlaceholder(__func__); }
- (BOOL)enterFullScreenMode:(nonnull NSScreen *)screen withOptions:(nullable NSDictionary<NSViewFullScreenModeOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (void)exitFullScreenModeWithOptions:(nullable NSDictionary<NSViewFullScreenModeOptionKey,id> *)options { AppKitPlaceholder(__func__); }
- (BOOL)isInFullScreenMode { AppKitPlaceholder(__func__); }
- (void)showDefinitionForAttributedString:(nullable NSAttributedString *)attrString atPoint:(NSPoint)textBaselineOrigin { AppKitPlaceholder(__func__); }
- (void)showDefinitionForAttributedString:(nullable NSAttributedString *)attrString range:(NSRange)targetRange options:(nullable NSDictionary<NSDefinitionOptionKey,id> *)options baselineOriginProvider:(NSPoint (^ _Nullable __strong)(NSRange))originProvider { AppKitPlaceholder(__func__); }
- (BOOL)isDrawingFindIndicator { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSGestureRecognizer *> *)gestureRecognizers { AppKitPlaceholder(__func__); }
- (void)setGestureRecognizers:(NSArray<__kindof NSGestureRecognizer *> *)value { AppKitPlaceholder(__func__); }
- (void)addGestureRecognizer:(nonnull NSGestureRecognizer *)gestureRecognizer { AppKitPlaceholder(__func__); }
- (void)removeGestureRecognizer:(nonnull NSGestureRecognizer *)gestureRecognizer { AppKitPlaceholder(__func__); }
- (NSViewExclusiveGestureBehavior)exclusiveGestureBehavior { AppKitPlaceholder(__func__); }
- (void)setExclusiveGestureBehavior:(NSViewExclusiveGestureBehavior)value { AppKitPlaceholder(__func__); }
- (NSTouchTypeMask)allowedTouchTypes { AppKitPlaceholder(__func__); }
- (void)setAllowedTouchTypes:(NSTouchTypeMask)value { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)safeAreaInsets { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)additionalSafeAreaInsets { AppKitPlaceholder(__func__); }
- (void)setAdditionalSafeAreaInsets:(NSEdgeInsets)value { AppKitPlaceholder(__func__); }
- (NSLayoutGuide *)safeAreaLayoutGuide { AppKitPlaceholder(__func__); }
- (NSRect)safeAreaRect { AppKitPlaceholder(__func__); }
- (NSLayoutGuide *)layoutMarginsGuide { AppKitPlaceholder(__func__); }
- (NSViewCornerConfiguration *)cornerConfiguration { AppKitPlaceholder(__func__); }
- (NSViewCornerRadii *)effectiveCornerRadii { AppKitPlaceholder(__func__); }
- (void)viewDidChangeEffectiveCornerRadii { AppKitPlaceholder(__func__); }
- (void)invalidateCornerConfiguration { AppKitPlaceholder(__func__); }
- (BOOL)prefersCompactControlSizeMetrics { AppKitPlaceholder(__func__); }
- (void)setPrefersCompactControlSizeMetrics:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)addCursorRect:(NSRect)rect cursor:(nonnull NSCursor *)object { AppKitPlaceholder(__func__); }
- (void)removeCursorRect:(NSRect)rect cursor:(nonnull NSCursor *)object { AppKitPlaceholder(__func__); }
- (void)discardCursorRects { AppKitPlaceholder(__func__); }
- (void)resetCursorRects { AppKitPlaceholder(__func__); }
- (NSTrackingRectTag)addTrackingRect:(NSRect)rect owner:(nonnull id)owner userData:(nullable void *)data assumeInside:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)removeTrackingRect:(NSTrackingRectTag)tag { AppKitPlaceholder(__func__); }
- (nonnull CADisplayLink *)displayLinkWithTarget:(nonnull id)target selector:(nonnull SEL)selector __attribute__((swift_name("displayLink(target:selector:)"))) { AppKitPlaceholder(__func__); }
- (void)dragImage:(nonnull NSImage *)image at:(NSPoint)viewLocation offset:(NSSize)initialOffset event:(nonnull NSEvent *)event pasteboard:(nonnull NSPasteboard *)pboard source:(nonnull id)sourceObj slideBack:(BOOL)slideFlag { AppKitPlaceholder(__func__); }
- (BOOL)dragFile:(nonnull NSString *)filename fromRect:(NSRect)rect slideBack:(BOOL)flag event:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (BOOL)dragPromisedFilesOfTypes:(nonnull NSArray<NSString *> *)typeArray fromRect:(NSRect)rect source:(nonnull id)sourceObject slideBack:(BOOL)flag event:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointToBase:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointFromBase:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)convertSizeToBase:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSSize)convertSizeFromBase:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSRect)convertRectToBase:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)convertRectFromBase:(NSRect)rect { AppKitPlaceholder(__func__); }
- (BOOL)performMnemonic:(nonnull NSString *)string { AppKitPlaceholder(__func__); }
- (BOOL)shouldDrawColor { AppKitPlaceholder(__func__); }
- (NSInteger)gState { AppKitPlaceholder(__func__); }
- (void)allocateGState { AppKitPlaceholder(__func__); }
- (oneway void)releaseGState { AppKitPlaceholder(__func__); }
- (void)setUpGState { AppKitPlaceholder(__func__); }
- (void)renewGState { AppKitPlaceholder(__func__); }
- (NSWritingToolsCoordinator *)writingToolsCoordinator { AppKitPlaceholder(__func__); }
- (void)setWritingToolsCoordinator:(NSWritingToolsCoordinator *)value { AppKitPlaceholder(__func__); }
- (NSMenuItem *)enclosingMenuItem { AppKitPlaceholder(__func__); }
- (NSCandidateListTouchBarItem *)candidateListTouchBarItem { AppKitPlaceholder(__func__); }
- (void)reflectScrolledClipView:(nonnull NSClipView *)clipView { AppKitPlaceholder(__func__); }
- (void)scrollClipView:(nonnull NSClipView *)clipView toPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSLayoutXAxisAnchor *)leadingAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutXAxisAnchor *)trailingAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutXAxisAnchor *)leftAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutXAxisAnchor *)rightAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutYAxisAnchor *)topAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutYAxisAnchor *)bottomAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutDimension *)widthAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutDimension *)heightAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutXAxisAnchor *)centerXAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutYAxisAnchor *)centerYAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutYAxisAnchor *)firstBaselineAnchor { AppKitPlaceholder(__func__); }
- (NSLayoutYAxisAnchor *)lastBaselineAnchor { AppKitPlaceholder(__func__); }
- (NSArray<NSLayoutConstraint *> *)constraints { AppKitPlaceholder(__func__); }
- (void)addConstraint:(nonnull NSLayoutConstraint *)constraint { AppKitPlaceholder(__func__); }
- (void)addConstraints:(nonnull NSArray<NSLayoutConstraint *> *)constraints { AppKitPlaceholder(__func__); }
- (void)removeConstraint:(nonnull NSLayoutConstraint *)constraint { AppKitPlaceholder(__func__); }
- (void)removeConstraints:(nonnull NSArray<NSLayoutConstraint *> *)constraints { AppKitPlaceholder(__func__); }
- (void)updateConstraintsForSubtreeIfNeeded { AppKitPlaceholder(__func__); }
- (void)updateConstraints { AppKitPlaceholder(__func__); }
- (BOOL)needsUpdateConstraints { AppKitPlaceholder(__func__); }
- (void)setNeedsUpdateConstraints:(BOOL)value { AppKitPlaceholder(__func__); }
+ (BOOL)requiresConstraintBasedLayout { AppKitPlaceholder(__func__); }
- (NSRect)alignmentRectForFrame:(NSRect)frame { AppKitPlaceholder(__func__); }
- (NSRect)frameForAlignmentRect:(NSRect)alignmentRect { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)alignmentRectInsets { AppKitPlaceholder(__func__); }
- (CGFloat)firstBaselineOffsetFromTop { AppKitPlaceholder(__func__); }
- (CGFloat)lastBaselineOffsetFromBottom { AppKitPlaceholder(__func__); }
- (CGFloat)baselineOffsetFromBottom { AppKitPlaceholder(__func__); }
- (NSSize)intrinsicContentSize { AppKitPlaceholder(__func__); }
- (void)invalidateIntrinsicContentSize { AppKitPlaceholder(__func__); }
- (NSLayoutPriority)contentHuggingPriorityForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)setContentHuggingPriority:(NSLayoutPriority)priority forOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (NSLayoutPriority)contentCompressionResistancePriorityForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)setContentCompressionResistancePriority:(NSLayoutPriority)priority forOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (BOOL)isHorizontalContentSizeConstraintActive { AppKitPlaceholder(__func__); }
- (void)setHorizontalContentSizeConstraintActive:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isVerticalContentSizeConstraintActive { AppKitPlaceholder(__func__); }
- (void)setVerticalContentSizeConstraintActive:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSSize)fittingSize { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSLayoutConstraint *> *)constraintsAffectingLayoutForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (BOOL)hasAmbiguousLayout { AppKitPlaceholder(__func__); }
- (void)exerciseAmbiguityInLayout { AppKitPlaceholder(__func__); }
- (void)addLayoutGuide:(nonnull NSLayoutGuide *)guide { AppKitPlaceholder(__func__); }
- (void)removeLayoutGuide:(nonnull NSLayoutGuide *)guide { AppKitPlaceholder(__func__); }
- (NSArray<NSLayoutGuide *> *)layoutGuides { AppKitPlaceholder(__func__); }
- (nonnull NSLayoutGuide *)layoutGuideForLayoutRegion:(nonnull NSViewLayoutRegion *)layoutRegion { AppKitPlaceholder(__func__); }
- (NSEdgeInsets)edgeInsetsForLayoutRegion:(nonnull NSViewLayoutRegion *)layoutRegion { AppKitPlaceholder(__func__); }
- (NSRect)rectForLayoutRegion:(nonnull NSViewLayoutRegion *)layoutRegion { AppKitPlaceholder(__func__); }
- (NSTextSelectionManager *)textSelectionManager { AppKitPlaceholder(__func__); }
- (void)setTextSelectionManager:(NSTextSelectionManager *)value { AppKitPlaceholder(__func__); }
- (BOOL)rulerView:(nonnull NSRulerView *)ruler shouldMoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (CGFloat)rulerView:(nonnull NSRulerView *)ruler willMoveMarker:(nonnull NSRulerMarker *)marker toLocation:(CGFloat)location { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler didMoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (BOOL)rulerView:(nonnull NSRulerView *)ruler shouldRemoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler didRemoveMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (BOOL)rulerView:(nonnull NSRulerView *)ruler shouldAddMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (CGFloat)rulerView:(nonnull NSRulerView *)ruler willAddMarker:(nonnull NSRulerMarker *)marker atLocation:(CGFloat)location { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler didAddMarker:(nonnull NSRulerMarker *)marker { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler handleMouseDown:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)rulerView:(nonnull NSRulerView *)ruler willSetClientView:(nonnull NSView *)newClient { AppKitPlaceholder(__func__); }
- (CGFloat)rulerView:(nonnull NSRulerView *)ruler locationForPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSPoint)rulerView:(nonnull NSRulerView *)ruler pointForLocation:(CGFloat)point { AppKitPlaceholder(__func__); }
- (BOOL)wantsBestResolutionOpenGLSurface { AppKitPlaceholder(__func__); }
- (void)setWantsBestResolutionOpenGLSurface:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)wantsExtendedDynamicRangeOpenGLSurface { AppKitPlaceholder(__func__); }
- (void)setWantsExtendedDynamicRangeOpenGLSurface:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPressureConfiguration *)pressureConfiguration { AppKitPlaceholder(__func__); }
- (void)setPressureConfiguration:(NSPressureConfiguration *)value { AppKitPlaceholder(__func__); }
@end

@implementation NSViewController (AppKitPlaceholders)
- (void)presentViewController:(nonnull NSViewController *)viewController animator:(nonnull id<NSViewControllerPresentationAnimator>)animator { AppKitPlaceholder(__func__); }
- (void)dismissViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (void)dismissController:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSViewController *> *)presentedViewControllers { AppKitPlaceholder(__func__); }
- (NSViewController *)presentingViewController { AppKitPlaceholder(__func__); }
- (void)presentViewControllerAsSheet:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (void)presentViewControllerAsModalWindow:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (void)presentViewController:(nonnull NSViewController *)viewController asPopoverRelativeToRect:(NSRect)positioningRect ofView:(nonnull NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge behavior:(NSPopoverBehavior)behavior { AppKitPlaceholder(__func__); }
- (void)presentViewController:(nonnull NSViewController *)viewController asPopoverRelativeToRect:(NSRect)positioningRect ofView:(nonnull NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge behavior:(NSPopoverBehavior)behavior hasFullSizeContent:(BOOL)hasFullSizeContent { AppKitPlaceholder(__func__); }
- (void)transitionFromViewController:(nonnull NSViewController *)fromViewController toViewController:(nonnull NSViewController *)toViewController options:(NSViewControllerTransitionOptions)options completionHandler:(void (^ _Nullable __strong)(void))completion { AppKitPlaceholder(__func__); }
- (NSViewController *)parentViewController { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSViewController *> *)childViewControllers { AppKitPlaceholder(__func__); }
- (void)setChildViewControllers:(NSArray<__kindof NSViewController *> *)value { AppKitPlaceholder(__func__); }
- (void)addChildViewController:(nonnull NSViewController *)childViewController { AppKitPlaceholder(__func__); }
- (void)removeFromParentViewController { AppKitPlaceholder(__func__); }
- (void)insertChildViewController:(nonnull NSViewController *)childViewController atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeChildViewControllerAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)preferredContentSizeDidChangeForViewController:(nonnull NSViewController *)viewController { AppKitPlaceholder(__func__); }
- (void)viewWillTransitionToSize:(NSSize)newSize { AppKitPlaceholder(__func__); }
- (NSStoryboard *)storyboard { AppKitPlaceholder(__func__); }
- (NSExtensionContext *)extensionContext { AppKitPlaceholder(__func__); }
- (NSView *)sourceItemView { AppKitPlaceholder(__func__); }
- (void)setSourceItemView:(NSView *)value { AppKitPlaceholder(__func__); }
- (NSPoint)preferredScreenOrigin { AppKitPlaceholder(__func__); }
- (void)setPreferredScreenOrigin:(NSPoint)value { AppKitPlaceholder(__func__); }
- (NSSize)preferredMinimumSize { AppKitPlaceholder(__func__); }
- (NSSize)preferredMaximumSize { AppKitPlaceholder(__func__); }
@end

@implementation NSWindow (AppKitPlaceholders)
+ (CGFloat)minFrameWidthWithTitle:(nonnull NSString *)title styleMask:(NSWindowStyleMask)style { AppKitPlaceholder(__func__); }
+ (NSWindowDepth)defaultDepthLimit { AppKitPlaceholder(__func__); }
- (NSString *)subtitle { AppKitPlaceholder(__func__); }
- (void)setSubtitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSWindowTitleVisibility)titleVisibility { AppKitPlaceholder(__func__); }
- (void)setTitleVisibility:(NSWindowTitleVisibility)value { AppKitPlaceholder(__func__); }
- (BOOL)titlebarAppearsTransparent { AppKitPlaceholder(__func__); }
- (void)setTitlebarAppearsTransparent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSWindowToolbarStyle)toolbarStyle { AppKitPlaceholder(__func__); }
- (void)setToolbarStyle:(NSWindowToolbarStyle)value { AppKitPlaceholder(__func__); }
- (id)contentLayoutGuide { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSTitlebarAccessoryViewController *> *)titlebarAccessoryViewControllers { AppKitPlaceholder(__func__); }
- (void)setTitlebarAccessoryViewControllers:(NSArray<__kindof NSTitlebarAccessoryViewController *> *)value { AppKitPlaceholder(__func__); }
- (void)addTitlebarAccessoryViewController:(nonnull NSTitlebarAccessoryViewController *)childViewController { AppKitPlaceholder(__func__); }
- (void)insertTitlebarAccessoryViewController:(nonnull NSTitlebarAccessoryViewController *)childViewController atIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (void)removeTitlebarAccessoryViewControllerAtIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSURL *)representedURL { AppKitPlaceholder(__func__); }
- (void)setRepresentedURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (NSString *)representedFilename { AppKitPlaceholder(__func__); }
- (void)setRepresentedFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (void)setTitleWithRepresentedFilename:(nonnull NSString *)filename { AppKitPlaceholder(__func__); }
- (BOOL)isExcludedFromWindowsMenu { AppKitPlaceholder(__func__); }
- (void)setExcludedFromWindowsMenu:(BOOL)value { AppKitPlaceholder(__func__); }
- (nullable NSText *)fieldEditor:(BOOL)createFlag forObject:(nullable id)object { AppKitPlaceholder(__func__); }
- (void)endEditingFor:(nullable id)object { AppKitPlaceholder(__func__); }
- (NSRect)constrainFrameRect:(NSRect)frameRect toScreen:(nullable NSScreen *)screen { AppKitPlaceholder(__func__); }
- (NSPoint)cascadeTopLeftFromPoint:(NSPoint)topLeftPoint { AppKitPlaceholder(__func__); }
- (NSRect)cascadingReferenceFrame { AppKitPlaceholder(__func__); }
- (NSTimeInterval)animationResizeTime:(NSRect)newFrame { AppKitPlaceholder(__func__); }
- (void)setFrame:(NSRect)frameRect display:(BOOL)displayFlag animate:(BOOL)animateFlag { AppKitPlaceholder(__func__); }
- (BOOL)inLiveResize { AppKitPlaceholder(__func__); }
- (NSSize)resizeIncrements { AppKitPlaceholder(__func__); }
- (void)setResizeIncrements:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)aspectRatio { AppKitPlaceholder(__func__); }
- (void)setAspectRatio:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)contentResizeIncrements { AppKitPlaceholder(__func__); }
- (void)setContentResizeIncrements:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)contentAspectRatio { AppKitPlaceholder(__func__); }
- (void)setContentAspectRatio:(NSSize)value { AppKitPlaceholder(__func__); }
- (BOOL)viewsNeedDisplay { AppKitPlaceholder(__func__); }
- (void)setViewsNeedDisplay:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)preservesContentDuringLiveResize { AppKitPlaceholder(__func__); }
- (void)setPreservesContentDuringLiveResize:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)update { AppKitPlaceholder(__func__); }
- (NSEventModifierFlags)resizeFlags { AppKitPlaceholder(__func__); }
- (BOOL)isZoomed { AppKitPlaceholder(__func__); }
- (void)zoom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)setContentBorderThickness:(CGFloat)thickness forEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (CGFloat)contentBorderThicknessForEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (void)setAutorecalculatesContentBorderThickness:(BOOL)flag forEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (BOOL)autorecalculatesContentBorderThicknessForEdge:(NSRectEdge)edge { AppKitPlaceholder(__func__); }
- (BOOL)isMovable { AppKitPlaceholder(__func__); }
- (void)setMovable:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isMovableByWindowBackground { AppKitPlaceholder(__func__); }
- (void)setMovableByWindowBackground:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)hidesOnDeactivate { AppKitPlaceholder(__func__); }
- (void)setHidesOnDeactivate:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)canHide { AppKitPlaceholder(__func__); }
- (void)setCanHide:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)center { AppKitPlaceholder(__func__); }
- (void)orderWindow:(NSWindowOrderingMode)place relativeTo:(NSInteger)otherWin { AppKitPlaceholder(__func__); }
- (NSImage *)miniwindowImage { AppKitPlaceholder(__func__); }
- (void)setMiniwindowImage:(NSImage *)value { AppKitPlaceholder(__func__); }
- (NSString *)miniwindowTitle { AppKitPlaceholder(__func__); }
- (void)setMiniwindowTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSDockTile *)dockTile { AppKitPlaceholder(__func__); }
- (BOOL)isDocumentEdited { AppKitPlaceholder(__func__); }
- (void)setDocumentEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)worksWhenModal { AppKitPlaceholder(__func__); }
- (BOOL)preventsApplicationTerminationWhenModal { AppKitPlaceholder(__func__); }
- (void)setPreventsApplicationTerminationWhenModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)convertRectToBacking:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSRect)convertRectFromBacking:(NSRect)rect { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointToBacking:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSPoint)convertPointFromBacking:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRect)backingAlignedRect:(NSRect)rect options:(NSAlignmentOptions)options { AppKitPlaceholder(__func__); }
- (void)performMiniaturize:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)performZoom:(nullable id)sender { AppKitPlaceholder(__func__); }
- (nonnull NSData *)dataWithEPSInsideRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (nonnull NSData *)dataWithPDFInsideRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)print:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)allowsToolTipsWhenApplicationIsInactive { AppKitPlaceholder(__func__); }
- (void)setAllowsToolTipsWhenApplicationIsInactive:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSBackingStoreType)backingType { AppKitPlaceholder(__func__); }
- (void)setBackingType:(NSBackingStoreType)value { AppKitPlaceholder(__func__); }
- (NSWindowLevel)level { AppKitPlaceholder(__func__); }
- (void)setLevel:(NSWindowLevel)value { AppKitPlaceholder(__func__); }
- (NSWindowDepth)depthLimit { AppKitPlaceholder(__func__); }
- (void)setDepthLimit:(NSWindowDepth)value { AppKitPlaceholder(__func__); }
- (void)setDynamicDepthLimit:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)hasDynamicDepthLimit { AppKitPlaceholder(__func__); }
- (NSScreen *)deepestScreen { AppKitPlaceholder(__func__); }
- (void)invalidateShadow { AppKitPlaceholder(__func__); }
- (NSWindowSharingType)sharingType { AppKitPlaceholder(__func__); }
- (void)setSharingType:(NSWindowSharingType)value { AppKitPlaceholder(__func__); }
- (BOOL)allowsConcurrentViewDrawing { AppKitPlaceholder(__func__); }
- (void)setAllowsConcurrentViewDrawing:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)displaysWhenScreenProfileChanges { AppKitPlaceholder(__func__); }
- (void)setDisplaysWhenScreenProfileChanges:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)canBecomeVisibleWithoutLogin { AppKitPlaceholder(__func__); }
- (void)setCanBecomeVisibleWithoutLogin:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSWindowCollectionBehavior)collectionBehavior { AppKitPlaceholder(__func__); }
- (void)setCollectionBehavior:(NSWindowCollectionBehavior)value { AppKitPlaceholder(__func__); }
- (NSWindowAnimationBehavior)animationBehavior { AppKitPlaceholder(__func__); }
- (void)setAnimationBehavior:(NSWindowAnimationBehavior)value { AppKitPlaceholder(__func__); }
- (BOOL)isOnActiveSpace { AppKitPlaceholder(__func__); }
- (void)toggleFullScreen:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSWindowPersistableFrameDescriptor)stringWithSavedFrame { AppKitPlaceholder(__func__); }
- (void)setFrameFromString:(nonnull NSWindowPersistableFrameDescriptor)string { AppKitPlaceholder(__func__); }
- (void)saveFrameUsingName:(nonnull NSWindowFrameAutosaveName)name { AppKitPlaceholder(__func__); }
- (BOOL)setFrameUsingName:(nonnull NSWindowFrameAutosaveName)name force:(BOOL)force { AppKitPlaceholder(__func__); }
- (BOOL)setFrameUsingName:(nonnull NSWindowFrameAutosaveName)name { AppKitPlaceholder(__func__); }
- (BOOL)setFrameAutosaveName:(nonnull NSWindowFrameAutosaveName)name { AppKitPlaceholder(__func__); }
- (NSWindowFrameAutosaveName)frameAutosaveName { AppKitPlaceholder(__func__); }
+ (void)removeFrameUsingName:(nonnull NSWindowFrameAutosaveName)name { AppKitPlaceholder(__func__); }
- (NSSize)contentMinSize { AppKitPlaceholder(__func__); }
- (void)setContentMinSize:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)contentMaxSize { AppKitPlaceholder(__func__); }
- (void)setContentMaxSize:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)minFullScreenContentSize { AppKitPlaceholder(__func__); }
- (void)setMinFullScreenContentSize:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSSize)maxFullScreenContentSize { AppKitPlaceholder(__func__); }
- (void)setMaxFullScreenContentSize:(NSSize)value { AppKitPlaceholder(__func__); }
- (NSDictionary<NSDeviceDescriptionKey,id> *)deviceDescription { AppKitPlaceholder(__func__); }
- (__kindof NSWindowController *)windowController { AppKitPlaceholder(__func__); }
- (void)setWindowController:(__kindof NSWindowController *)value { AppKitPlaceholder(__func__); }
- (void)beginSheet:(nonnull NSWindow *)sheetWindow completionHandler:(void (^ _Nullable __strong)(NSModalResponse))handler { AppKitPlaceholder(__func__); }
- (void)beginCriticalSheet:(nonnull NSWindow *)sheetWindow completionHandler:(void (^ _Nullable __strong)(NSModalResponse))handler { AppKitPlaceholder(__func__); }
- (void)endSheet:(nonnull NSWindow *)sheetWindow { AppKitPlaceholder(__func__); }
- (void)endSheet:(nonnull NSWindow *)sheetWindow returnCode:(NSModalResponse)returnCode { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSWindow *> *)sheets { AppKitPlaceholder(__func__); }
- (NSWindow *)attachedSheet { AppKitPlaceholder(__func__); }
- (BOOL)isSheet { AppKitPlaceholder(__func__); }
- (NSWindow *)sheetParent { AppKitPlaceholder(__func__); }
+ (nullable NSButton *)standardWindowButton:(NSWindowButton)b forStyleMask:(NSWindowStyleMask)styleMask { AppKitPlaceholder(__func__); }
- (nullable NSButton *)standardWindowButton:(NSWindowButton)b { AppKitPlaceholder(__func__); }
- (void)addChildWindow:(nonnull NSWindow *)childWin ordered:(NSWindowOrderingMode)place { AppKitPlaceholder(__func__); }
- (void)removeChildWindow:(nonnull NSWindow *)childWin { AppKitPlaceholder(__func__); }
- (NSArray<__kindof NSWindow *> *)childWindows { AppKitPlaceholder(__func__); }
- (NSWindow *)parentWindow { AppKitPlaceholder(__func__); }
- (void)setParentWindow:(NSWindow *)value { AppKitPlaceholder(__func__); }
- (NSColorSpace *)colorSpace { AppKitPlaceholder(__func__); }
- (void)setColorSpace:(NSColorSpace *)value { AppKitPlaceholder(__func__); }
- (BOOL)canRepresentDisplayGamut:(NSDisplayGamut)displayGamut { AppKitPlaceholder(__func__); }
+ (nullable NSArray<NSNumber *> *)windowNumbersWithOptions:(NSWindowNumberListOptions)options { AppKitPlaceholder(__func__); }
+ (NSInteger)windowNumberAtPoint:(NSPoint)point belowWindowWithWindowNumber:(NSInteger)windowNumber { AppKitPlaceholder(__func__); }
- (NSWindowOcclusionState)occlusionState { AppKitPlaceholder(__func__); }
- (NSTitlebarSeparatorStyle)titlebarSeparatorStyle { AppKitPlaceholder(__func__); }
- (void)setTitlebarSeparatorStyle:(NSTitlebarSeparatorStyle)value { AppKitPlaceholder(__func__); }
- (NSViewController *)contentViewController { AppKitPlaceholder(__func__); }
- (void)setContentViewController:(NSViewController *)value { AppKitPlaceholder(__func__); }
+ (nonnull instancetype)windowWithContentViewController:(nonnull NSViewController *)contentViewController { AppKitPlaceholder(__func__); }
- (void)performWindowDragWithEvent:(nonnull NSEvent *)event { AppKitPlaceholder(__func__); }
- (void)selectNextKeyView:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectPreviousKeyView:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectKeyViewFollowingView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)selectKeyViewPrecedingView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (NSSelectionDirection)keyViewSelectionDirection { AppKitPlaceholder(__func__); }
- (NSButtonCell *)defaultButtonCell { AppKitPlaceholder(__func__); }
- (void)setDefaultButtonCell:(NSButtonCell *)value { AppKitPlaceholder(__func__); }
- (void)disableKeyEquivalentForDefaultButtonCell { AppKitPlaceholder(__func__); }
- (void)enableKeyEquivalentForDefaultButtonCell { AppKitPlaceholder(__func__); }
- (BOOL)autorecalculatesKeyViewLoop { AppKitPlaceholder(__func__); }
- (void)setAutorecalculatesKeyViewLoop:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)recalculateKeyViewLoop { AppKitPlaceholder(__func__); }
- (NSToolbar *)toolbar { AppKitPlaceholder(__func__); }
- (void)setToolbar:(NSToolbar *)value { AppKitPlaceholder(__func__); }
- (void)toggleToolbarShown:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)runToolbarCustomizationPalette:(nullable id)sender { AppKitPlaceholder(__func__); }
- (BOOL)showsToolbarButton { AppKitPlaceholder(__func__); }
- (void)setShowsToolbarButton:(BOOL)value { AppKitPlaceholder(__func__); }
+ (BOOL)allowsAutomaticWindowTabbing { AppKitPlaceholder(__func__); }
+ (void)setAllowsAutomaticWindowTabbing:(BOOL)value { AppKitPlaceholder(__func__); }
+ (NSWindowUserTabbingPreference)userTabbingPreference { AppKitPlaceholder(__func__); }
- (NSWindowTabbingMode)tabbingMode { AppKitPlaceholder(__func__); }
- (void)setTabbingMode:(NSWindowTabbingMode)value { AppKitPlaceholder(__func__); }
- (NSWindowTabbingIdentifier)tabbingIdentifier { AppKitPlaceholder(__func__); }
- (void)setTabbingIdentifier:(NSWindowTabbingIdentifier)value { AppKitPlaceholder(__func__); }
- (void)selectNextTab:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)selectPreviousTab:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)moveTabToNewWindow:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)mergeAllWindows:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggleTabBar:(nullable id)sender { AppKitPlaceholder(__func__); }
- (void)toggleTabOverview:(nullable id)sender { AppKitPlaceholder(__func__); }
- (NSArray<NSWindow *> *)tabbedWindows { AppKitPlaceholder(__func__); }
- (void)addTabbedWindow:(nonnull NSWindow *)window ordered:(NSWindowOrderingMode)ordered { AppKitPlaceholder(__func__); }
- (NSWindowTab *)tab { AppKitPlaceholder(__func__); }
- (NSWindowTabGroup *)tabGroup { AppKitPlaceholder(__func__); }
- (void)transferWindowSharingToWindow:(nonnull NSWindow *)window completionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (BOOL)hasActiveWindowSharingSession { AppKitPlaceholder(__func__); }
- (void)requestSharingOfWindow:(nonnull NSWindow *)window completionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler __attribute__((swift_name("requestSharingOfWindow(_:completionHandler:)"))) { AppKitPlaceholder(__func__); }
- (void)requestSharingOfWindowUsingPreview:(nonnull NSImage *)image title:(nonnull NSString *)title completionHandler:(nonnull void (^)(NSError * _Nullable __strong))completionHandler __attribute__((swift_name("requestSharingOfWindow(usingPreview:title:completionHandler:)"))) { AppKitPlaceholder(__func__); }
- (NSUserInterfaceLayoutDirection)windowTitlebarLayoutDirection { AppKitPlaceholder(__func__); }
- (void)trackEventsMatchingMask:(NSEventMask)mask timeout:(NSTimeInterval)timeout mode:(nonnull NSRunLoopMode)mode handler:(nonnull void (^)(NSEvent * _Nullable __strong, BOOL * _Nonnull))trackingHandler { AppKitPlaceholder(__func__); }
- (nullable NSEvent *)nextEventMatchingMask:(NSEventMask)mask { AppKitPlaceholder(__func__); }
- (nullable NSEvent *)nextEventMatchingMask:(NSEventMask)mask untilDate:(nullable NSDate *)expiration inMode:(nonnull NSRunLoopMode)mode dequeue:(BOOL)deqFlag { AppKitPlaceholder(__func__); }
- (void)discardEventsMatchingMask:(NSEventMask)mask beforeEvent:(nullable NSEvent *)lastEvent { AppKitPlaceholder(__func__); }
- (void)postEvent:(nonnull NSEvent *)event atStart:(BOOL)flag { AppKitPlaceholder(__func__); }
- (NSEvent *)currentEvent { AppKitPlaceholder(__func__); }
- (NSPoint)mouseLocationOutsideOfEventStream { AppKitPlaceholder(__func__); }
- (void)disableCursorRects { AppKitPlaceholder(__func__); }
- (void)enableCursorRects { AppKitPlaceholder(__func__); }
- (void)discardCursorRects { AppKitPlaceholder(__func__); }
- (BOOL)areCursorRectsEnabled { AppKitPlaceholder(__func__); }
- (void)invalidateCursorRectsForView:(nonnull NSView *)view { AppKitPlaceholder(__func__); }
- (void)resetCursorRects { AppKitPlaceholder(__func__); }
- (nonnull NSDraggingSession *)beginDraggingSessionWithItems:(nonnull NSArray<NSDraggingItem *> *)items event:(nonnull NSEvent *)event source:(nonnull id<NSDraggingSource>)source { AppKitPlaceholder(__func__); }
- (void)dragImage:(nonnull NSImage *)image at:(NSPoint)baseLocation offset:(NSSize)initialOffset event:(nonnull NSEvent *)event pasteboard:(nonnull NSPasteboard *)pboard source:(nonnull id)sourceObj slideBack:(BOOL)slideFlag { AppKitPlaceholder(__func__); }
- (void)registerForDraggedTypes:(nonnull NSArray<NSPasteboardType> *)newTypes { AppKitPlaceholder(__func__); }
- (void)unregisterDraggedTypes { AppKitPlaceholder(__func__); }
- (nonnull CADisplayLink *)displayLinkWithTarget:(nonnull id)target selector:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (BOOL)disablesDirectTouchSystemGestures { AppKitPlaceholder(__func__); }
- (void)setDisablesDirectTouchSystemGestures:(BOOL)value { AppKitPlaceholder(__func__); }
- (void)cacheImageInRect:(NSRect)rect { AppKitPlaceholder(__func__); }
- (void)restoreCachedImage { AppKitPlaceholder(__func__); }
- (void)discardCachedImage { AppKitPlaceholder(__func__); }
+ (void)menuChanged:(nonnull NSMenu *)menu { AppKitPlaceholder(__func__); }
- (NSInteger)gState { AppKitPlaceholder(__func__); }
- (NSPoint)convertBaseToScreen:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSPoint)convertScreenToBase:(NSPoint)point { AppKitPlaceholder(__func__); }
- (CGFloat)userSpaceScaleFactor { AppKitPlaceholder(__func__); }
- (void)useOptimizedDrawing:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)canStoreColor { AppKitPlaceholder(__func__); }
- (void)disableFlushWindow { AppKitPlaceholder(__func__); }
- (void)enableFlushWindow { AppKitPlaceholder(__func__); }
- (BOOL)isFlushWindowDisabled { AppKitPlaceholder(__func__); }
- (void)flushWindow { AppKitPlaceholder(__func__); }
- (void)flushWindowIfNeeded { AppKitPlaceholder(__func__); }
- (BOOL)isAutodisplay { AppKitPlaceholder(__func__); }
- (void)setAutodisplay:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSGraphicsContext *)graphicsContext { AppKitPlaceholder(__func__); }
- (BOOL)isOneShot { AppKitPlaceholder(__func__); }
- (void)setOneShot:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSWindowBackingLocation)preferredBackingLocation { AppKitPlaceholder(__func__); }
- (void)setPreferredBackingLocation:(NSWindowBackingLocation)value { AppKitPlaceholder(__func__); }
- (NSWindowBackingLocation)backingLocation { AppKitPlaceholder(__func__); }
- (BOOL)showsResizeIndicator { AppKitPlaceholder(__func__); }
- (void)setShowsResizeIndicator:(BOOL)value { AppKitPlaceholder(__func__); }
- (nullable NSWindow *)initWithWindowRef:(nonnull void *)windowRef { AppKitPlaceholder(__func__); }
- (void *)windowRef { AppKitPlaceholder(__func__); }
- (void)disableScreenUpdatesUntilFlush { AppKitPlaceholder(__func__); }
- (void)updateConstraintsIfNeeded { AppKitPlaceholder(__func__); }
- (NSLayoutAttribute)anchorAttributeForOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)setAnchorAttribute:(NSLayoutAttribute)attr forOrientation:(NSLayoutConstraintOrientation)orientation { AppKitPlaceholder(__func__); }
- (void)visualizeConstraints:(nullable NSArray<NSLayoutConstraint *> *)constraints { AppKitPlaceholder(__func__); }
- (NSArray<NSDrawer *> *)drawers { AppKitPlaceholder(__func__); }
- (BOOL)hasCloseBox { AppKitPlaceholder(__func__); }
- (BOOL)hasTitleBar { AppKitPlaceholder(__func__); }
- (BOOL)isFloatingPanel { AppKitPlaceholder(__func__); }
- (BOOL)isMiniaturizable { AppKitPlaceholder(__func__); }
- (BOOL)isModalPanel { AppKitPlaceholder(__func__); }
- (BOOL)isResizable { AppKitPlaceholder(__func__); }
- (BOOL)isZoomable { AppKitPlaceholder(__func__); }
- (NSInteger)orderedIndex { AppKitPlaceholder(__func__); }
- (void)setOrderedIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (void)setIsMiniaturized:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)setIsVisible:(BOOL)flag { AppKitPlaceholder(__func__); }
- (void)setIsZoomed:(BOOL)flag { AppKitPlaceholder(__func__); }
- (nullable id)handleCloseScriptCommand:(nonnull NSCloseCommand *)command { AppKitPlaceholder(__func__); }
- (nullable id)handlePrintScriptCommand:(nonnull NSScriptCommand *)command { AppKitPlaceholder(__func__); }
- (nullable id)handleSaveScriptCommand:(nonnull NSScriptCommand *)command { AppKitPlaceholder(__func__); }
- (BOOL)isRestorable { AppKitPlaceholder(__func__); }
- (void)setRestorable:(BOOL)value { AppKitPlaceholder(__func__); }
- (Class<NSWindowRestoration>)restorationClass { AppKitPlaceholder(__func__); }
- (void)setRestorationClass:(Class<NSWindowRestoration>)value { AppKitPlaceholder(__func__); }
- (void)disableSnapshotRestoration { AppKitPlaceholder(__func__); }
- (void)enableSnapshotRestoration { AppKitPlaceholder(__func__); }
@end

@implementation NSWindowController (AppKitPlaceholders)
- (NSStoryboard *)storyboard { AppKitPlaceholder(__func__); }
- (void)dismissController:(nullable id)sender { AppKitPlaceholder(__func__); }
@end

@implementation NSWorkspace (AppKitPlaceholders)
- (BOOL)setDesktopImageURL:(nonnull NSURL *)url forScreen:(nonnull NSScreen *)screen options:(nonnull NSDictionary<NSWorkspaceDesktopImageOptionKey,id> *)options error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nullable NSURL *)desktopImageURLForScreen:(nonnull NSScreen *)screen { AppKitPlaceholder(__func__); }
- (nullable NSDictionary<NSWorkspaceDesktopImageOptionKey,id> *)desktopImageOptionsForScreen:(nonnull NSScreen *)screen { AppKitPlaceholder(__func__); }
- (void)requestAuthorizationOfType:(NSWorkspaceAuthorizationType)type completionHandler:(nonnull void (^)(NSWorkspaceAuthorization * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
- (BOOL)openFile:(nonnull NSString *)fullPath { AppKitPlaceholder(__func__); }
- (BOOL)openFile:(nonnull NSString *)fullPath withApplication:(nullable NSString *)appName { AppKitPlaceholder(__func__); }
- (BOOL)openFile:(nonnull NSString *)fullPath withApplication:(nullable NSString *)appName andDeactivate:(BOOL)flag { AppKitPlaceholder(__func__); }
- (BOOL)launchApplication:(nonnull NSString *)appName { AppKitPlaceholder(__func__); }
- (nullable NSRunningApplication *)launchApplicationAtURL:(nonnull NSURL *)url options:(NSWorkspaceLaunchOptions)options configuration:(nonnull NSDictionary<NSWorkspaceLaunchConfigurationKey,id> *)configuration error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nullable NSRunningApplication *)openURL:(nonnull NSURL *)url options:(NSWorkspaceLaunchOptions)options configuration:(nonnull NSDictionary<NSWorkspaceLaunchConfigurationKey,id> *)configuration error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (nullable NSRunningApplication *)openURLs:(nonnull NSArray<NSURL *> *)urls withApplicationAtURL:(nonnull NSURL *)applicationURL options:(NSWorkspaceLaunchOptions)options configuration:(nonnull NSDictionary<NSWorkspaceLaunchConfigurationKey,id> *)configuration error:(NSError *__autoreleasing _Nullable * _Nullable)error { AppKitPlaceholder(__func__); }
- (BOOL)launchApplication:(nonnull NSString *)appName showIcon:(BOOL)showIcon autolaunch:(BOOL)autolaunch { AppKitPlaceholder(__func__); }
- (nullable NSString *)fullPathForApplication:(nonnull NSString *)appName { AppKitPlaceholder(__func__); }
- (nullable NSString *)absolutePathForAppBundleWithIdentifier:(nonnull NSString *)bundleIdentifier { AppKitPlaceholder(__func__); }
- (BOOL)launchAppWithBundleIdentifier:(nonnull NSString *)bundleIdentifier options:(NSWorkspaceLaunchOptions)options additionalEventParamDescriptor:(nullable NSAppleEventDescriptor *)descriptor launchIdentifier:(NSNumber * _Nullable __autoreleasing * _Nullable)identifier { AppKitPlaceholder(__func__); }
- (BOOL)openURLs:(nonnull NSArray<NSURL *> *)urls withAppBundleIdentifier:(nullable NSString *)bundleIdentifier options:(NSWorkspaceLaunchOptions)options additionalEventParamDescriptor:(nullable NSAppleEventDescriptor *)descriptor launchIdentifiers:(NSArray<NSNumber *> * _Nullable __autoreleasing * _Nullable)identifiers { AppKitPlaceholder(__func__); }
- (BOOL)openTempFile:(nonnull NSString *)fullPath { AppKitPlaceholder(__func__); }
- (void)findApplications { AppKitPlaceholder(__func__); }
- (void)noteUserDefaultsChanged { AppKitPlaceholder(__func__); }
- (void)slideImage:(nonnull NSImage *)image from:(NSPoint)fromPoint to:(NSPoint)toPoint { AppKitPlaceholder(__func__); }
- (void)checkForRemovableMedia { AppKitPlaceholder(__func__); }
- (void)noteFileSystemChanged { AppKitPlaceholder(__func__); }
- (BOOL)fileSystemChanged { AppKitPlaceholder(__func__); }
- (BOOL)userDefaultsChanged { AppKitPlaceholder(__func__); }
- (nullable NSArray *)mountNewRemovableMedia { AppKitPlaceholder(__func__); }
- (nullable NSDictionary *)activeApplication { AppKitPlaceholder(__func__); }
- (nullable NSArray *)mountedLocalVolumePaths { AppKitPlaceholder(__func__); }
- (nullable NSArray *)mountedRemovableMedia { AppKitPlaceholder(__func__); }
- (nullable NSArray *)launchedApplications { AppKitPlaceholder(__func__); }
- (BOOL)openFile:(nonnull NSString *)fullPath fromImage:(nullable NSImage *)image at:(NSPoint)point inView:(nullable NSView *)view { AppKitPlaceholder(__func__); }
- (BOOL)performFileOperation:(nonnull NSWorkspaceFileOperationName)operation source:(nonnull NSString *)source destination:(nonnull NSString *)destination files:(nonnull NSArray *)files tag:(nullable NSInteger *)tag { AppKitPlaceholder(__func__); }
- (BOOL)getInfoForFile:(nonnull NSString *)fullPath application:(NSString * _Nullable __autoreleasing * _Nullable)appName type:(NSString * _Nullable __autoreleasing * _Nullable)type { AppKitPlaceholder(__func__); }
- (nonnull NSImage *)iconForFileType:(nonnull NSString *)fileType { AppKitPlaceholder(__func__); }
- (nullable NSString *)typeOfFile:(nonnull NSString *)absoluteFilePath error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
- (nullable NSString *)localizedDescriptionForType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (nullable NSString *)preferredFilenameExtensionForType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (BOOL)filenameExtension:(nonnull NSString *)filenameExtension isValidForType:(nonnull NSString *)typeName { AppKitPlaceholder(__func__); }
- (BOOL)type:(nonnull NSString *)firstTypeName conformsToType:(nonnull NSString *)secondTypeName { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityDisplayShouldIncreaseContrast { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityDisplayShouldDifferentiateWithoutColor { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityDisplayShouldReduceTransparency { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityDisplayShouldReduceMotion { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityDisplayShouldInvertColors { AppKitPlaceholder(__func__); }
- (BOOL)isVoiceOverEnabled { AppKitPlaceholder(__func__); }
- (BOOL)isSwitchControlEnabled { AppKitPlaceholder(__func__); }
- (NSArray<NSRunningApplication *> *)runningApplications { AppKitPlaceholder(__func__); }
@end

@implementation NSBezierPath (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSCell (AppKitProtocolStubs)
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSColor (AppKitProtocolStubs)
- (NSString *)accessibilityName { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSCursor (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSEvent (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSFont (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSImage (AppKitProtocolStubs)
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { AppKitPlaceholder(__func__); }
+ (nullable instancetype)objectWithItemProviderData:(nonnull NSData *)data typeIdentifier:(nonnull NSString *)typeIdentifier error:(NSError *__autoreleasing _Nullable * _Nullable)outError { AppKitPlaceholder(__func__); }
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider { AppKitPlaceholder(__func__); }
- (nullable NSProgress *)loadDataWithTypeIdentifier:(nonnull NSString *)typeIdentifier forItemProviderCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable __strong))completionHandler { AppKitPlaceholder(__func__); }
+ (nonnull NSArray<NSPasteboardType> *)readableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nonnull NSArray<NSPasteboardType> *)writableTypesForPasteboard:(nonnull NSPasteboard *)pasteboard { AppKitPlaceholder(__func__); }
- (nullable id)pasteboardPropertyListForType:(nonnull NSPasteboardType)type { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSImageRep (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSMenu (AppKitProtocolStubs)
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (NSAppearance *)appearance { AppKitPlaceholder(__func__); }
- (void)setAppearance:(NSAppearance *)value { AppKitPlaceholder(__func__); }
- (NSAppearance *)effectiveAppearance { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSMenuItem (AppKitProtocolStubs)
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSParagraphStyle (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSResponder (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (void)restoreUserActivityState:(nonnull NSUserActivity *)userActivity { AppKitPlaceholder(__func__); }
@end

@implementation NSTextAttachment (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForBounds:(CGRect)imageBounds textContainer:(nullable NSTextContainer *)textContainer characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (CGRect)attachmentBoundsForTextContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)lineFrag glyphPosition:(CGPoint)position characterIndex:(NSUInteger)charIndex { AppKitPlaceholder(__func__); }
- (nullable NSImage *)imageForBounds:(CGRect)bounds attributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer { AppKitPlaceholder(__func__); }
- (CGRect)attachmentBoundsForAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)attributes location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer proposedLineFragment:(CGRect)proposedLineFragment position:(CGPoint)position { AppKitPlaceholder(__func__); }
- (nullable NSTextAttachmentViewProvider *)viewProviderForParentView:(nullable NSView *)parentView location:(nonnull id<NSTextLocation>)location textContainer:(nullable NSTextContainer *)textContainer { AppKitPlaceholder(__func__); }
@end

@implementation NSTrackingArea (AppKitProtocolStubs)
- (void)encodeWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { AppKitPlaceholder(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { AppKitPlaceholder(__func__); }
@end

@implementation NSApplication (AppKitProtocolStubs)
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
@end

@implementation NSBitmapImageRep (AppKitProtocolStubs)
+ (BOOL)supportsSecureCoding { AppKitPlaceholder(__func__); }
@end

@implementation NSView (AppKitProtocolStubs)
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
@end

@implementation NSWindow (AppKitProtocolStubs)
- (BOOL)isAccessibilityElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityElement:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrame { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrame:(NSRect)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFocused { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocused:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityActivationPoint { AppKitPlaceholder(__func__); }
- (void)setAccessibilityActivationPoint:(NSPoint)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTopLevelUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTopLevelUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSURL *)accessibilityURL { AppKitPlaceholder(__func__); }
- (void)setAccessibilityURL:(NSURL *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValue:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityValueDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityValueDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySubrole)accessibilitySubrole { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySubrole:(NSAccessibilitySubrole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityTitle { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitle:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityTitleUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTitleUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityNextContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNextContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityOrientation)accessibilityOrientation { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrientation:(NSAccessibilityOrientation)value { AppKitPlaceholder(__func__); }
- (id)accessibilityOverflowButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOverflowButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityParent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityParent:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityPlaceholderValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPlaceholderValue:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityPreviousContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityPreviousContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRole)accessibilityRole { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRole:(NSAccessibilityRole)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityRoleDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRoleDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilitySearchMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySearchMenu:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelected { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelected:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityServesAsTitleForUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityServesAsTitleForUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityShownMenu { AppKitPlaceholder(__func__); }
- (void)setAccessibilityShownMenu:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMaxValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMaxValue:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLinkedUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLinkedUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityIdentifier { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHelp { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHelp:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityFilename { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFilename:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityExpanded { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExpanded:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEdited { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEdited:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityEnabled { AppKitPlaceholder(__func__); }
- (void)setAccessibilityEnabled:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityChildren { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildren:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray<id<NSAccessibilityElement>> *)accessibilityChildrenInNavigationOrder { AppKitPlaceholder(__func__); }
- (void)setAccessibilityChildrenInNavigationOrder:(NSArray<id<NSAccessibilityElement>> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityClearButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityClearButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCancelButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCancelButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityProtectedContent { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProtectedContent:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityContents { AppKitPlaceholder(__func__); }
- (void)setAccessibilityContents:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityLabel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabel:(NSString *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityAlternateUIVisible { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAlternateUIVisible:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedFocusElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedFocusElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityRequired { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRequired:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomRotor *> *)accessibilityCustomRotors { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomRotors:(NSArray<NSAccessibilityCustomRotor *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSString *> *)accessibilityUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUserInputLabels:(NSArray<NSString *> *)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAttributedString *> *)accessibilityAttributedUserInputLabels { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAttributedUserInputLabels:(NSArray<NSAttributedString *> *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityApplicationFocusedUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityApplicationFocusedUIElement:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMainWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMainWindow:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityHidden { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHidden:(BOOL)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityFrontmost { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFrontmost:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFocusedWindow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFocusedWindow:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityWindows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWindows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityExtrasMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityExtrasMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMenuBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMenuBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnTitles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnTitles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityOrderedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityOrderedByRow:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityHorizontalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityVerticalUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityHorizontalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityVerticalUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityHandles { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHandles:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityWarningValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityWarningValue:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCriticalValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCriticalValue:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityDisclosed { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosed:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedByRow { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedByRow:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDisclosedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosedRows:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityDisclosureLevel { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDisclosureLevel:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityMarkerUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerValues:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMarkerGroupUIElement { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerGroupUIElement:(id)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityUnits)accessibilityUnits { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnits:(NSAccessibilityUnits)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityUnitDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityUnitDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilityRulerMarkerType)accessibilityRulerMarkerType { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRulerMarkerType:(NSAccessibilityRulerMarkerType)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityMarkerTypeDescription { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMarkerTypeDescription:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHorizontalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHorizontalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityVerticalScrollBar { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVerticalScrollBar:(id)value { AppKitPlaceholder(__func__); }
- (NSArray<NSNumber *> *)accessibilityAllowedValues { AppKitPlaceholder(__func__); }
- (void)setAccessibilityAllowedValues:(NSArray<NSNumber *> *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityLabelUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (float)accessibilityLabelValue { AppKitPlaceholder(__func__); }
- (void)setAccessibilityLabelValue:(float)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySplitters { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySplitters:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDecrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDecrementButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityIncrementButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIncrementButton:(id)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityTabs { AppKitPlaceholder(__func__); }
- (void)setAccessibilityTabs:(NSArray *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityHeader { AppKitPlaceholder(__func__); }
- (void)setAccessibilityHeader:(id)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityColumnCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityRowCount { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowCount:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityIndex { AppKitPlaceholder(__func__); }
- (void)setAccessibilityIndex:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedRows { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedRows:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedColumns { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedColumns:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSAccessibilitySortDirection)accessibilitySortDirection { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySortDirection:(NSAccessibilitySortDirection)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityRowHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySelectedCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityVisibleCells { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCells:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilityColumnHeaderUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnHeaderUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRowIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityRowIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityColumnIndexRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityColumnIndexRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityInsertionPointLineNumber { AppKitPlaceholder(__func__); }
- (void)setAccessibilityInsertionPointLineNumber:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySharedCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray *)accessibilitySharedTextUIElements { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySharedTextUIElements:(NSArray *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityVisibleCharacterRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilityVisibleCharacterRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityNumberOfCharacters { AppKitPlaceholder(__func__); }
- (void)setAccessibilityNumberOfCharacters:(NSInteger)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilitySelectedText { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedText:(NSString *)value { AppKitPlaceholder(__func__); }
- (NSRange)accessibilitySelectedTextRange { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRange:(NSRange)value { AppKitPlaceholder(__func__); }
- (NSArray<NSValue *> *)accessibilitySelectedTextRanges { AppKitPlaceholder(__func__); }
- (void)setAccessibilitySelectedTextRanges:(NSArray<NSValue *> *)value { AppKitPlaceholder(__func__); }
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForLine:(NSInteger)line { AppKitPlaceholder(__func__); }
- (nullable NSString *)accessibilityStringForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForPosition:(NSPoint)point { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSRect)accessibilityFrameForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range { AppKitPlaceholder(__func__); }
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (NSInteger)accessibilityLineForIndex:(NSInteger)index { AppKitPlaceholder(__func__); }
- (id)accessibilityToolbarButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityToolbarButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityModal { AppKitPlaceholder(__func__); }
- (void)setAccessibilityModal:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityProxy { AppKitPlaceholder(__func__); }
- (void)setAccessibilityProxy:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMain { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMain:(BOOL)value { AppKitPlaceholder(__func__); }
- (id)accessibilityFullScreenButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityFullScreenButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityGrowArea { AppKitPlaceholder(__func__); }
- (void)setAccessibilityGrowArea:(id)value { AppKitPlaceholder(__func__); }
- (NSString *)accessibilityDocument { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDocument:(NSString *)value { AppKitPlaceholder(__func__); }
- (id)accessibilityDefaultButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityDefaultButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityCloseButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCloseButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityZoomButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityZoomButton:(id)value { AppKitPlaceholder(__func__); }
- (id)accessibilityMinimizeButton { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimizeButton:(id)value { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilityMinimized { AppKitPlaceholder(__func__); }
- (void)setAccessibilityMinimized:(BOOL)value { AppKitPlaceholder(__func__); }
- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions { AppKitPlaceholder(__func__); }
- (void)setAccessibilityCustomActions:(NSArray<NSAccessibilityCustomAction *> *)value { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformCancel { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformConfirm { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDecrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformDelete { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformIncrement { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPick { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformPress { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformRaise { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowAlternateUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowDefaultUI { AppKitPlaceholder(__func__); }
- (BOOL)accessibilityPerformShowMenu { AppKitPlaceholder(__func__); }
- (BOOL)isAccessibilitySelectorAllowed:(nonnull SEL)selector { AppKitPlaceholder(__func__); }
- (nonnull instancetype)animator { AppKitPlaceholder(__func__); }
- (NSDictionary<NSAnimatablePropertyKey,id> *)animations { AppKitPlaceholder(__func__); }
- (void)setAnimations:(NSDictionary<NSAnimatablePropertyKey,id> *)value { AppKitPlaceholder(__func__); }
- (nullable id)animationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
+ (nullable id)defaultAnimationForKey:(nonnull NSAnimatablePropertyKey)key { AppKitPlaceholder(__func__); }
- (NSUserInterfaceItemIdentifier)identifier { AppKitPlaceholder(__func__); }
- (void)setIdentifier:(NSUserInterfaceItemIdentifier)value { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSButton (AppKitProtocolStubs)
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

@implementation NSTextField (AppKitProtocolStubs)
- (NSTextContentType)contentType { AppKitPlaceholder(__func__); }
- (void)setContentType:(NSTextContentType)value { AppKitPlaceholder(__func__); }
- (BOOL)validateUserInterfaceItem:(nonnull id<NSValidatedUserInterfaceItem>)item { AppKitPlaceholder(__func__); }
@end

#endif
